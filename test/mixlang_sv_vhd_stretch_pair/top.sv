module mixlang_sv_vhd_stretch_pair
  (input  logic clk,
   input  logic rst_n,
   input  logic x_0,
   output logic y_0,
   input  logic x_1,
   output logic y_1);
  stretch #(.N(3), .CB(2)) u0 (.clk(clk),
    .rst_n(rst_n),
    .x(x_0),
    .y(y_0));
  stretch #(.N(5), .CB(3)) u1 (.clk(clk),
    .rst_n(rst_n),
    .x(x_1),
    .y(y_1));
endmodule
