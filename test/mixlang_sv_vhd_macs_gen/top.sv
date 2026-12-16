module mixlang_sv_vhd_macs_gen
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [11:0] c,
   output logic [11:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    macs #(.W(3)) u (.a(a[i*(3) +: (3)]),
      .b(b[i*(3) +: (3)]),
      .c(c[i*(6) +: (6)]),
      .y(y[i*(6) +: (6)]));
  end
endmodule
