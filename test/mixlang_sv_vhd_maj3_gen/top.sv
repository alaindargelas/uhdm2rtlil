module mixlang_sv_vhd_maj3_gen
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [5:0] c,
   output logic [5:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    maj3 #(.W(3)) u (.a(a[i*(3) +: (3)]),
      .b(b[i*(3) +: (3)]),
      .c(c[i*(3) +: (3)]),
      .y(y[i*(3) +: (3)]));
  end
endmodule
