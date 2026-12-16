module cmpmax #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  logic g;
  assign g  = SGN ? ($signed(a) > $signed(b)) : (a > b);
  assign gt = g;
  assign mx = g ? a : b;
endmodule
