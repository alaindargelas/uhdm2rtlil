module cmpmax_dir1 #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  cmpmax_dir2 #(.W(W), .SGN(SGN)) u0 (.a(a),
    .b(b),
    .gt(gt),
    .mx(mx));
endmodule
