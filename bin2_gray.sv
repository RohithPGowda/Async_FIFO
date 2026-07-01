parameter WIDTH = 4;

// Function to convert binary to Gray code
function automatic [WIDTH-1:0] bin2gray(input [WIDTH-1:0] bin);
    return (bin >> 1) ^ bin;
endfunction

// Function to convert Gray code to binary
function automatic [WIDTH-1:0] gray2bin(input [WIDTH-1:0] gray);
    int i;
    gray2bin = gray;
    for (i = WIDTH-2; i >= 0; i--)
        gray2bin[i] = gray2bin[i+1] ^ gray[i];
endfunction

// Function to check if a Gray code transition is invalid
function automatic bit check_invalid_transition(
    input [WIDTH-1:0] current_gray,
    input [WIDTH-1:0] previous_gray
);
    int i, bit_changes;
    bit [WIDTH-1:0] diff;

    diff = current_gray ^ previous_gray;  // Bitwise difference
    bit_changes = 0;

    for (i = 0; i < WIDTH; i++)
        bit_changes += diff[i];           // Count how many bits changed

    return (bit_changes > 1);             // Invalid if more than 1 bit changed
endfunction

module gray_monitor #(parameter WIDTH=4) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic [WIDTH-1:0] current_gray,
    output bit                invalid
);
    logic [WIDTH-1:0] prev_gray;  // Storage for previous value

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) prev_gray <= '0;
        else        prev_gray <= current_gray;  // Update storage
    end

    assign invalid = check_invalid_transition(current_gray, prev_gray);
endmodule
