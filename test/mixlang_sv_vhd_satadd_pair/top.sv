module mixlang_sv_vhd_satadd_pair
  (input  logic [4:0] a_0,
   input  logic [4:0] b_0,
   output logic [4:0] s_0,
   output logic ovf_0,
   input  logic [6:0] a_1,
   input  logic [6:0] b_1,
   output logic [6:0] s_1,
   output logic ovf_1);
  satadd #(.W(5)) u0 (.a(a_0),
    .b(b_0),
    .s(s_0),
    .ovf(ovf_0));
  satadd #(.W(7)) u1 (.a(a_1),
    .b(b_1),
    .s(s_1),
    .ovf(ovf_1));
endmodule
