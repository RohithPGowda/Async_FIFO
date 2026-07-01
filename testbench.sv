`timescale 1ns/1ps

`include "transaction.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "referencemodel.sv"
`include "env.sv"
`include "test.sv"

// FIFO Interface
interface async_fifo_if #(parameter WIDTH = 8) ();
    logic              wclk;
    logic              wrst_n;
    logic              w_en;
    logic [WIDTH-1:0]  wdata;
    logic              full;

    logic              rclk;
    logic              rrst_n;
    logic              r_en;
    logic [WIDTH-1:0]  rdata;
    logic              empty;
endinterface

module testbench;
    // Parameters
    parameter WIDTH = 8;
    parameter DEPTH = 16;
    parameter ADDR  = 4;

    // Interface instance
    async_fifo_if #(WIDTH) vif();

    // Clock generation
    initial forever #5  vif.wclk = ~vif.wclk;
    initial forever #7  vif.rclk = ~vif.rclk;

    // DUT instantiation
    async_fifo #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH),
        .ADDR(ADDR)
    ) dut (
        .wclk    (vif.wclk),
        .wrst_n  (vif.wrst_n),
        .w_en    (vif.w_en),
        .wdata   (vif.wdata),
        .full    (vif.full),
        .rclk    (vif.rclk),
        .rrst_n  (vif.rrst_n),
        .r_en    (vif.r_en),
        .rdata   (vif.rdata),
        .empty   (vif.empty)
    );

    // Test class instance
    fifo_test #(WIDTH, DEPTH) test;

    // Top-level testbench logic
    initial begin
        // Initialize clocks and resets
        vif.wclk = 0;
        vif.rclk = 0;
        vif.wrst_n = 0;
        vif.rrst_n = 0;

        // Apply reset
        #10;
        vif.wrst_n = 1;
        vif.rrst_n = 1;

        // Run the test
        test = new(vif);
        test.run_test();
    end
endmodule
