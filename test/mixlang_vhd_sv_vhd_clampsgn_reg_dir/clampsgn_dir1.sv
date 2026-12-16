module clampsgn_dir1 #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [W-1:0] x,
   output logic signed [W-1:0] y,
   output logic hit);
  clampsgn #(.W(W), .LIM(LIM)) u0 (.x(x),
    .y(y),
    .hit(hit));
endmodule
