module fifo_mem #(parameter WIDTH=8, DEPTH=16, ADDR=4) (
    input  logic              wclk,
    input  logic              we,
    input  logic [ADDR-1:0]   waddr,
    input  logic [WIDTH-1:0]  wdata,
    input  logic              rclk,
    input  logic [ADDR-1:0]   raddr,
    output logic [WIDTH-1:0]  rdata
);
    logic [WIDTH-1:0] mem [0:DEPTH-1];
    always_ff @(posedge wclk)
        if (we)
            mem[waddr] <= wdata;
    always_ff @(posedge rclk)
        rdata <= mem[raddr];
endmodule
