// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_stretch #(parameter int N = 3,
    parameter int CB = 2)
  (input  logic clk,
   input  logic rst_n,
   input  logic x,
   output logic y);
  int left;
  always @(posedge clk) left <= !rst_n ? 0 : x ? N : (left > 0 ? left - 1 : 0);
  assign y = x || left > 0;
endmodule

module mixlang_sv_vhd_stretch_pair_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic x_0,
   output logic y_0,
   input  logic x_1,
   output logic y_1);
  r_stretch #(.N(3), .CB(2)) u0 (.clk(clk),
    .rst_n(rst_n),
    .x(x_0),
    .y(y_0));
  r_stretch #(.N(5), .CB(3)) u1 (.clk(clk),
    .rst_n(rst_n),
    .x(x_1),
    .y(y_1));
endmodule
