module mixlang_sv_vhd_cmpmax_gen
  (input  logic [19:0] a,
   input  logic [19:0] b,
   output logic [3:0] gt,
   output logic [19:0] mx);
  for (genvar i = 0; i < 4; i++) begin : gen_u
    cmpmax #(.W(5), .SGN((((i) % 2) == 1))) u (.a(a[i*(5) +: (5)]),
      .b(b[i*(5) +: (5)]),
      .gt(gt[i]),
      .mx(mx[i*(5) +: (5)]));
  end
endmodule
