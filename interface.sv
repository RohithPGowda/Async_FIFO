interface async_fifo_if #(parameter WIDTH = 8);

    // Write domain signals
    logic        wclk;
    logic        wrst_n;
    logic        w_en;
    logic [WIDTH-1:0] wdata;
    logic        full;

    // Read domain signals
    logic        rclk;
    logic        rrst_n;
    logic        r_en;
    logic [WIDTH-1:0] rdata;
    logic        empty;

    // Optional: Clocking blocks for timing control (if you want)
    clocking cb_w @(posedge wclk);
        output wrst_n, w_en, wdata;
        input  full;
    endclocking

    clocking cb_r @(posedge rclk);
        output rrst_n, r_en;
        input  rdata, empty;
    endclocking

endinterface
