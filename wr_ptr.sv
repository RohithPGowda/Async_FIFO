module wptr_logic #(parameter ADDR=4) (
    input  logic              wclk,
    input  logic              rst_n,
    input  logic              w_en,
    input  logic [ADDR:0]     rptr_gray_sync,
    output logic [ADDR:0]     wptr_bin,
    output logic [ADDR:0]     wptr_gray,
    output logic              full
);
    logic [ADDR:0] wptr_bin_next, wptr_gray_next;
    assign wptr_bin_next  = wptr_bin + (w_en & ~full);
    assign wptr_gray_next = (wptr_bin_next >> 1) ^ wptr_bin_next;

    always_ff @(posedge wclk or negedge rst_n) begin
        if (!rst_n) begin
            wptr_bin  <= '0;
            wptr_gray <= '0;
        end else begin
            wptr_bin  <= wptr_bin_next;
            wptr_gray <= wptr_gray_next;
        end
    end

    // Full condition: next Gray pointer equals read pointer with MSBs inverted
    assign full = (wptr_gray_next == {~rptr_gray_sync[ADDR:ADDR-1], rptr_gray_sync[ADDR-2:0]});
endmodule
