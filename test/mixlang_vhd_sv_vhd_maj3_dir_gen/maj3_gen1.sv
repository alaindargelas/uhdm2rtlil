module maj3_gen1 #(parameter int W = 4)
  (input  logic [3*(W)-1:0] a,
   input  logic [3*(W)-1:0] b,
   input  logic [3*(W)-1:0] c,
   output logic [3*(W)-1:0] y);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    maj3 #(.W(W)) u (.a(a[i*(W) +: (W)]),
      .b(b[i*(W) +: (W)]),
      .c(c[i*(W) +: (W)]),
      .y(y[i*(W) +: (W)]));
  end
endmodule
