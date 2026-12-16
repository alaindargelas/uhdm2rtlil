module mskeq #(parameter int W = 6)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] m,
   output logic eq,
   output logic [W-1:0] diff);
  assign diff = (a ^ b) & m;
  assign eq   = diff == '0;
endmodule
