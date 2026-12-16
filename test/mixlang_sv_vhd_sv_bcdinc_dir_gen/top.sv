module mixlang_sv_vhd_sv_bcdinc_dir_gen
  (input  logic [15:0] d,
   input  logic [1:0] ci,
   output logic [15:0] q,
   output logic [1:0] co);
  bcdinc_gen1 #(.ND(2)) u0 (.d(d),
    .ci(ci),
    .q(q),
    .co(co));
endmodule
