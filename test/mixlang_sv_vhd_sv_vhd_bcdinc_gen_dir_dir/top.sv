module mixlang_sv_vhd_sv_vhd_bcdinc_gen_dir_dir
  (input  logic [7:0] d,
   input  logic [1:0] ci,
   output logic [7:0] q,
   output logic [1:0] co);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    bcdinc_dir1 #(.ND(1)) u (.d(d[i*(4) +: (4)]),
      .ci(ci[i]),
      .q(q[i*(4) +: (4)]),
      .co(co[i]));
  end
endmodule
