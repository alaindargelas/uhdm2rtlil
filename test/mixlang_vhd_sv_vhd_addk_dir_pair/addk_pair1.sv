module addk_pair1 #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a_0,
   output logic [W-1:0] y_0,
   output logic eqk_0,
   input  logic [(W+1)-1:0] a_1,
   output logic [(W+1)-1:0] y_1,
   output logic eqk_1);
  addk #(.W(W), .K(K)) u0 (.a(a_0),
    .y(y_0),
    .eqk(eqk_0));
  addk #(.W(W+1), .K(K+7)) u1 (.a(a_1),
    .y(y_1),
    .eqk(eqk_1));
endmodule
