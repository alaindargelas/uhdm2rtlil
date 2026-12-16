// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_cmpmax #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  always_comb begin
    logic [W:0] ea, eb;
    ea = {1'b0, SGN ? {~a[W-1], a[W-2:0]} : a};
    eb = {1'b0, SGN ? {~b[W-1], b[W-2:0]} : b};
    gt = ea > eb;
    mx = gt ? a : b;
  end
endmodule

module r_cmpmax_pair1 #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a_0,
   input  logic [W-1:0] b_0,
   output logic gt_0,
   output logic [W-1:0] mx_0,
   input  logic [(W+2)-1:0] a_1,
   input  logic [(W+2)-1:0] b_1,
   output logic gt_1,
   output logic [(W+2)-1:0] mx_1);
  r_cmpmax #(.W(W), .SGN(SGN)) u0 (.a(a_0),
    .b(b_0),
    .gt(gt_0),
    .mx(mx_0));
  r_cmpmax #(.W(W+2), .SGN(SGN)) u1 (.a(a_1),
    .b(b_1),
    .gt(gt_1),
    .mx(mx_1));
endmodule

module mixlang_sv_vhd_sv_cmpmax_dir_pair_ref
  (input  logic [3:0] a_0,
   input  logic [3:0] b_0,
   output logic gt_0,
   output logic [3:0] mx_0,
   input  logic [5:0] a_1,
   input  logic [5:0] b_1,
   output logic gt_1,
   output logic [5:0] mx_1);
  r_cmpmax_pair1 #(.W(4), .SGN(1'b1)) u0 (.a_0(a_0),
    .b_0(b_0),
    .gt_0(gt_0),
    .mx_0(mx_0),
    .a_1(a_1),
    .b_1(b_1),
    .gt_1(gt_1),
    .mx_1(mx_1));
endmodule
