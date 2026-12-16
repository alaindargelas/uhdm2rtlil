module macs #(parameter int W = 4)
  (input  logic signed [W-1:0] a,
   input  logic signed [W-1:0] b,
   input  logic signed [2*W-1:0] c,
   output logic signed [2*W-1:0] y);
  assign y = a * b + c;
endmodule
