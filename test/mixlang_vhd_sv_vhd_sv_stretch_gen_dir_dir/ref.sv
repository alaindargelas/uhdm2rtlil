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

module r_stretch_dir2 #(parameter int N = 3,
    parameter int CB = 2)
  (input  logic clk,
   input  logic rst_n,
   input  logic x,
   output logic y);
  r_stretch #(.N(N), .CB(CB)) u0 (.clk(clk),
    .rst_n(rst_n),
    .x(x),
    .y(y));
endmodule

module r_stretch_dir1 #(parameter int N = 3,
    parameter int CB = 2)
  (input  logic clk,
   input  logic rst_n,
   input  logic x,
   output logic y);
  r_stretch_dir2 #(.N(N), .CB(CB)) u0 (.clk(clk),
    .rst_n(rst_n),
    .x(x),
    .y(y));
endmodule

module mixlang_vhd_sv_vhd_sv_stretch_gen_dir_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] x,
   output logic [1:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_stretch_dir1 #(.N(i+2), .CB(2)) u (.clk(clk),
      .rst_n(rst_n),
      .x(x[i]),
      .y(y[i]));
  end
endmodule
