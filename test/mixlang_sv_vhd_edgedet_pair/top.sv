module mixlang_sv_vhd_edgedet_pair
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] x_0,
   output logic [2:0] p_0,
   input  logic [1:0] x_1,
   output logic [1:0] p_1);
  edgedet #(.W(3), .RISE(1'b1)) u0 (.clk(clk),
    .rst(rst),
    .x(x_0),
    .p(p_0));
  edgedet #(.W(2), .RISE(1'b0)) u1 (.clk(clk),
    .rst(rst),
    .x(x_1),
    .p(p_1));
endmodule
