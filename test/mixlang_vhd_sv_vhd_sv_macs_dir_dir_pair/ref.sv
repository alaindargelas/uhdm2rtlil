// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_macs #(parameter int W = 4)
  (input  logic signed [W-1:0] a,
   input  logic signed [W-1:0] b,
   input  logic signed [2*W-1:0] c,
   output logic signed [2*W-1:0] y);
  assign y = (2*W)'(int'(a) * int'(b) + int'(c));
endmodule

module r_macs_pair2 #(parameter int W = 4)
  (input  logic signed [W-1:0] a_0,
   input  logic signed [W-1:0] b_0,
   input  logic signed [2*W-1:0] c_0,
   output logic signed [2*W-1:0] y_0,
   input  logic signed [(W+1)-1:0] a_1,
   input  logic signed [(W+1)-1:0] b_1,
   input  logic signed [2*(W+1)-1:0] c_1,
   output logic signed [2*(W+1)-1:0] y_1);
  r_macs #(.W(W)) u0 (.a(a_0),
    .b(b_0),
    .c(c_0),
    .y(y_0));
  r_macs #(.W(W+1)) u1 (.a(a_1),
    .b(b_1),
    .c(c_1),
    .y(y_1));
endmodule

module r_macs_dir1 #(parameter int W = 4)
  (input  logic signed [W-1:0] a_0,
   input  logic signed [W-1:0] b_0,
   input  logic signed [2*W-1:0] c_0,
   output logic signed [2*W-1:0] y_0,
   input  logic signed [(W+1)-1:0] a_1,
   input  logic signed [(W+1)-1:0] b_1,
   input  logic signed [2*(W+1)-1:0] c_1,
   output logic signed [2*(W+1)-1:0] y_1);
  r_macs_pair2 #(.W(W)) u0 (.a_0(a_0),
    .b_0(b_0),
    .c_0(c_0),
    .y_0(y_0),
    .a_1(a_1),
    .b_1(b_1),
    .c_1(c_1),
    .y_1(y_1));
endmodule

module mixlang_vhd_sv_vhd_sv_macs_dir_dir_pair_ref
  (input  logic signed [2:0] a_0,
   input  logic signed [2:0] b_0,
   input  logic signed [5:0] c_0,
   output logic signed [5:0] y_0,
   input  logic signed [3:0] a_1,
   input  logic signed [3:0] b_1,
   input  logic signed [7:0] c_1,
   output logic signed [7:0] y_1);
  r_macs_dir1 #(.W(3)) u0 (.a_0(a_0),
    .b_0(b_0),
    .c_0(c_0),
    .y_0(y_0),
    .a_1(a_1),
    .b_1(b_1),
    .c_1(c_1),
    .y_1(y_1));
endmodule
