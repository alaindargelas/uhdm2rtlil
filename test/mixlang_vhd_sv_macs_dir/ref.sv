// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_macs #(parameter int W = 4)
  (input  logic signed [W-1:0] a,
   input  logic signed [W-1:0] b,
   input  logic signed [2*W-1:0] c,
   output logic signed [2*W-1:0] y);
  assign y = (2*W)'(int'(a) * int'(b) + int'(c));
endmodule

module mixlang_vhd_sv_macs_dir_ref
  (input  logic signed [4:0] a,
   input  logic signed [4:0] b,
   input  logic signed [9:0] c,
   output logic signed [9:0] y);
  r_macs #(.W(5)) u0 (.a(a),
    .b(b),
    .c(c),
    .y(y));
endmodule
