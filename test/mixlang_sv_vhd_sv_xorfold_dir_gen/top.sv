module mixlang_sv_vhd_sv_xorfold_dir_gen
  (input  logic [17:0] a,
   output logic [5:0] y);
  xorfold_gen1 #(.W(2), .K(3)) u0 (.a(a),
    .y(y));
endmodule
