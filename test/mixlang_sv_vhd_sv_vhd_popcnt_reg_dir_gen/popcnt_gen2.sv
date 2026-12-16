module popcnt_gen2 #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [2*(W)-1:0] a,
   output logic [2*(CW)-1:0] c);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    popcnt #(.W(W), .CW(CW)) u (.a(a[i*(W) +: (W)]),
      .c(c[i*(CW) +: (CW)]));
  end
endmodule
