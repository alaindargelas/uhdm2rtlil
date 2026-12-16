module popcnt #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [W-1:0] a,
   output logic [CW-1:0] c);
  always_comb begin
    c = '0;
    for (int k = 0; k < W; k++) c = c + CW'(a[k]);
  end
endmodule
