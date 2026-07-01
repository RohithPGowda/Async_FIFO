module rptr_logic #(parameter ADDR=4) (
    input  logic              rclk,
    input  logic              rst_n,
    input  logic              r_en,
    input  logic [ADDR:0]     wptr_gray_sync,
    output logic [ADDR:0]     rptr_bin,
    output logic [ADDR:0]     rptr_gray,
    output logic              empty
);
    logic [ADDR:0] rptr_bin_next, rptr_gray_next;
    assign rptr_bin_next  = rptr_bin + (r_en & ~empty);
    assign rptr_gray_next = (rptr_bin_next >> 1) ^ rptr_bin_next;

    always_ff @(posedge rclk or negedge rst_n) begin
        if (!rst_n) begin
            rptr_bin  <= '0;
            rptr_gray <= '0;
        end else begin
            rptr_bin  <= rptr_bin_next;
            rptr_gray <= rptr_gray_next;
        end
    end

    // Empty condition: next Gray pointer equals synchronized write pointer
    assign empty = (rptr_gray_next == wptr_gray_sync);
endmodule
