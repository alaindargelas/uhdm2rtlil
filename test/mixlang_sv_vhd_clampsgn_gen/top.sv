module mixlang_sv_vhd_clampsgn_gen
  (input  logic [17:0] x,
   output logic [17:0] y,
   output logic [2:0] hit);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    clampsgn #(.W(6), .LIM(7+5*i)) u (.x(x[i*(6) +: (6)]),
      .y(y[i*(6) +: (6)]),
      .hit(hit[i]));
  end
endmodule
