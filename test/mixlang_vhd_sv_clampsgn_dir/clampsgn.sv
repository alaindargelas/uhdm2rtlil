module clampsgn #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [W-1:0] x,
   output logic signed [W-1:0] y,
   output logic hit);
  assign y   = (x > LIM) ? W'(LIM) : (x < -LIM) ? W'(-LIM) : x;
  assign hit = (x > LIM) || (x < -LIM);
endmodule
