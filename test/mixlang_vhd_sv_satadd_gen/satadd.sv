module satadd #(parameter int W = 8)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic [W-1:0] s,
   output logic ovf);
  logic [W:0] t;
  assign t   = {1'b0, a} + {1'b0, b};
  assign s   = t[W] ? {W{1'b1}} : t[W-1:0];
  assign ovf = t[W];
endmodule
