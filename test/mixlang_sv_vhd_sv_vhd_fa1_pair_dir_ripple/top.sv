module mixlang_sv_vhd_sv_vhd_fa1_pair_dir_ripple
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
  fa1_dir1 #(.N(2)) u0 (.a(a_0),
    .b(b_0),
    .ci(ci_0),
    .s(s_0),
    .co(co_0));
  fa1_dir1 #(.N(4)) u1 (.a(a_1),
    .b(b_1),
    .ci(ci_1),
    .s(s_1),
    .co(co_1));
endmodule
