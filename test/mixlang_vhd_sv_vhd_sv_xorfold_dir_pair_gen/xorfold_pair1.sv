module xorfold_pair1 #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [2*(W*K)-1:0] a_0,
   output logic [2*(W)-1:0] y_0,
   input  logic [2*((W+1)*(K+1))-1:0] a_1,
   output logic [2*((W+1))-1:0] y_1);
  xorfold_gen2 #(.W(W), .K(K)) u0 (.a(a_0),
    .y(y_0));
  xorfold_gen2 #(.W(W+1), .K(K+1)) u1 (.a(a_1),
    .y(y_1));
endmodule
