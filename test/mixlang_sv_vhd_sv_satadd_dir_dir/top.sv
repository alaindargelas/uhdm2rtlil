module mixlang_sv_vhd_sv_satadd_dir_dir
  (input  logic [4:0] a,
   input  logic [4:0] b,
   output logic [4:0] s,
   output logic ovf);
  satadd_dir1 #(.W(4)) u0 (.a(a),
    .b(b),
    .s(s),
    .ovf(ovf));
endmodule
