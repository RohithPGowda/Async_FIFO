module sync2 #(parameter WIDTH=4)(input logic clk,input logic rst_n,input logic [WIDTH-1:0] d,output logic [WIDTH-1:0] q);
  logic [WIDTH-1:0] q1;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      q1<=1'b0;
      q<=1'b0;
    end
    else begin
      q1<=d;
      q<=q1;
    end
    end
 
endmodule