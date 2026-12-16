module mixlang_sv_vhd_sv_addk_pair_dir
  (input  logic [4:0] a_0,
   output logic [4:0] y_0,
   output logic eqk_0,
   input  logic [3:0] a_1,
   output logic [3:0] y_1,
   output logic eqk_1);
  addk_dir1 #(.W(5), .K(-17)) u0 (.a(a_0),
    .y(y_0),
    .eqk(eqk_0));
  addk_dir1 #(.W(4), .K(5)) u1 (.a(a_1),
    .y(y_1),
    .eqk(eqk_1));
endmodule
