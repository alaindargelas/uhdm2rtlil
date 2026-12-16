module addk #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  assign y   = a + W'(K);
  assign eqk = a == W'(K);
endmodule
