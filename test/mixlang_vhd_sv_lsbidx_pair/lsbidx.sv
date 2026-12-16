module lsbidx #(parameter int W = 8,
    parameter int B = 3)
  (input  logic [W-1:0] r,
   output logic [B-1:0] idx,
   output logic vld);
  always_comb begin
    idx = '0;
    vld = 1'b0;
    for (int k = W-1; k >= 0; k--)
      if (r[k]) begin idx = B'(k); vld = 1'b1; end
  end
endmodule
