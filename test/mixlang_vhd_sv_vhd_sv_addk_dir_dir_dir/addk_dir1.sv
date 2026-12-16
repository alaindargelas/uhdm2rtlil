module addk_dir1 #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  addk_dir2 #(.W(W), .K(K)) u0 (.a(a),
    .y(y),
    .eqk(eqk));
endmodule
