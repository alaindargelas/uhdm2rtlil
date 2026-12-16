module mixlang_sv_vhd_sv_vhd_satadd_dir_dir_pair
  (input  logic [4:0] a_0,
   input  logic [4:0] b_0,
   output logic [4:0] s_0,
   output logic ovf_0,
   input  logic [5:0] a_1,
   input  logic [5:0] b_1,
   output logic [5:0] s_1,
   output logic ovf_1);
  satadd_dir1 #(.W(5)) u0 (.a_0(a_0),
    .b_0(b_0),
    .s_0(s_0),
    .ovf_0(ovf_0),
    .a_1(a_1),
    .b_1(b_1),
    .s_1(s_1),
    .ovf_1(ovf_1));
endmodule
