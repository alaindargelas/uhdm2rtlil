module mixlang_sv_vhd_addk_gen
  (input  logic [11:0] a,
   output logic [11:0] y,
   output logic [2:0] eqk);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    addk #(.W(4), .K(3*i-4)) u (.a(a[i*(4) +: (4)]),
      .y(y[i*(4) +: (4)]),
      .eqk(eqk[i]));
  end
endmodule
