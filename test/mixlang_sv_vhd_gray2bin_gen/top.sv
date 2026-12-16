module mixlang_sv_vhd_gray2bin_gen
  (input  logic [11:0] g,
   output logic [11:0] b);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    gray2bin #(.W(4)) u (.g(g[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]));
  end
endmodule
