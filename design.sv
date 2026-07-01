`include "syn.sv"
`include "bin2_gray.sv"
`include "fifo.sv"
`include "wr_ptr.sv"
`include "rd_ptr.sv"
// Code your design here

module async_fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 16,
    parameter ADDR  = 4
) (
    input  logic              wclk,
    input  logic              wrst_n,
    input  logic              w_en,
    input  logic [WIDTH-1:0]  wdata,
    output logic              full,

    input  logic              rclk,
    input  logic              rrst_n,
    input  logic              r_en,
    output logic [WIDTH-1:0]  rdata,
    output logic              empty
);

    logic [ADDR:0] wptr_bin, wptr_gray, rptr_bin, rptr_gray;
    logic [ADDR:0] rptr_gray_sync, wptr_gray_sync;

    // Write pointer logic
    wptr_logic #(.ADDR(ADDR)) wptr_inst (
        .wclk(wclk),
        .rst_n(wrst_n),
        .w_en(w_en),
        .rptr_gray_sync(rptr_gray_sync),
        .wptr_bin(wptr_bin),
        .wptr_gray(wptr_gray),
        .full(full)
    );

    // Read pointer logic
    rptr_logic #(.ADDR(ADDR)) rptr_inst (
        .rclk(rclk),
        .rst_n(rrst_n),
        .r_en(r_en),
        .wptr_gray_sync(wptr_gray_sync),
        .rptr_bin(rptr_bin),
        .rptr_gray(rptr_gray),
        .empty(empty)
    );

    // Synchronize pointers across domains
    sync2 #(.WIDTH(ADDR+1)) sync_r2w (
        .clk(wclk),
        .rst_n(wrst_n),
        .d(rptr_gray),
        .q(rptr_gray_sync)
    );
    sync2 #(.WIDTH(ADDR+1)) sync_w2r (
        .clk(rclk),
        .rst_n(rrst_n),
        .d(wptr_gray),
        .q(wptr_gray_sync)
    );

    // FIFO memory
    fifo_mem #(.WIDTH(WIDTH), .DEPTH(DEPTH), .ADDR(ADDR)) mem_inst (
        .wclk(wclk),
        .we(w_en & ~full),
        .waddr(wptr_bin[ADDR-1:0]),
        .wdata(wdata),
        .rclk(rclk),
        .raddr(rptr_bin[ADDR-1:0]),
        .rdata(rdata)
    );

    // Optional: Gray code transition monitors
    bit wptr_invalid, rptr_invalid;
    gray_monitor #(ADDR+1) gm_w (
        .clk(wclk),
        .rst_n(wrst_n),
        .current_gray(wptr_gray),
        .invalid(wptr_invalid)
    );
    gray_monitor #(ADDR+1) gm_r (
        .clk(rclk),
        .rst_n(rrst_n),
        .current_gray(rptr_gray),
        .invalid(rptr_invalid)
    );

endmodule