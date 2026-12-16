module edgedet_pair1 #(parameter int W = 4)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] x_0,
   output logic [W-1:0] p_0,
   input  logic [W-1:0] x_1,
   output logic [W-1:0] p_1);
  edgedet_dir2 #(.W(W), .RISE(1'b1)) u0 (.clk(clk),
    .rst(rst),
    .x(x_0),
    .p(p_0));
  edgedet_dir2 #(.W(W), .RISE(1'b0)) u1 (.clk(clk),
    .rst(rst),
    .x(x_1),
    .p(p_1));
endmodule
