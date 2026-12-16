module xorfold #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [W*K-1:0] a,
   output logic [W-1:0] y);
  always_comb begin
    y = '0;
    for (int k = 0; k < K; k++) y ^= a[k*W +: W];
  end
endmodule
