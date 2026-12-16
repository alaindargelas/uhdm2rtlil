module gray2bin #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  always_comb begin
    b[W-1] = g[W-1];
    for (int k = W-2; k >= 0; k--) b[k] = b[k+1] ^ g[k];
  end
endmodule
