module maj3 #(parameter int W = 4)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] c,
   output logic [W-1:0] y);
  assign y = (a & b) | (a & c) | (b & c);
endmodule
