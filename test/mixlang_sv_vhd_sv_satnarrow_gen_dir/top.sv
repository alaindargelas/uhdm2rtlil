module mixlang_sv_vhd_sv_satnarrow_gen_dir
  (input  logic [11:0] x,
   output logic [7:0] y,
   output logic [1:0] sat);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    satnarrow_dir1 #(.WI(6), .WO(4)) u (.x(x[i*(6) +: (6)]),
      .y(y[i*(4) +: (4)]),
      .sat(sat[i]));
  end
endmodule
