module muxn #(parameter int W = 4,
    parameter int B = 2)
  (input  logic [W*2**B-1:0] d,
   input  logic [B-1:0] s,
   output logic [W-1:0] y);
  assign y = d[s*W +: W];
endmodule
