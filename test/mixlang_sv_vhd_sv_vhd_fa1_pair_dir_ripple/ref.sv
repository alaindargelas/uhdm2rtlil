// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_fa1
  (input  logic a,
   input  logic b,
   input  logic ci,
   output logic s,
   output logic co);
  assign {co, s} = 2'(a) + 2'(b) + 2'(ci);
endmodule

module r_fa1_ripple2 #(parameter int N = 4)
  (input  logic [N-1:0] a,
   input  logic [N-1:0] b,
   input  logic ci,
   output logic [N-1:0] s,
   output logic co);
  logic [N:0] c;
  assign c[0] = ci;
  for (genvar i = 0; i < N; i++) begin : gen_u
    r_fa1 u (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end
  assign co = c[N];
endmodule

module r_fa1_dir1 #(parameter int N = 4)
  (input  logic [N-1:0] a,
   input  logic [N-1:0] b,
   input  logic ci,
   output logic [N-1:0] s,
   output logic co);
  r_fa1_ripple2 #(.N(N)) u0 (.a(a),
    .b(b),
    .ci(ci),
    .s(s),
    .co(co));
endmodule

module mixlang_sv_vhd_sv_vhd_fa1_pair_dir_ripple_ref
  (input  logic [1:0] a_0,
   input  logic [1:0] b_0,
   input  logic ci_0,
   output logic [1:0] s_0,
   output logic co_0,
   input  logic [3:0] a_1,
   input  logic [3:0] b_1,
   input  logic ci_1,
   output logic [3:0] s_1,
   output logic co_1);
  r_fa1_dir1 #(.N(2)) u0 (.a(a_0),
    .b(b_0),
    .ci(ci_0),
    .s(s_0),
    .co(co_0));
  r_fa1_dir1 #(.N(4)) u1 (.a(a_1),
    .b(b_1),
    .ci(ci_1),
    .s(s_1),
    .co(co_1));
endmodule
