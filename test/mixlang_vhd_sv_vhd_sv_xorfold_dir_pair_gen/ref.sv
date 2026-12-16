// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_xorfold #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [W*K-1:0] a,
   output logic [W-1:0] y);
  always_comb for (int j = 0; j < W; j++) begin
    y[j] = 0;
    for (int k = 0; k < K; k++) y[j] = y[j] ^ a[k*W + j];
  end
endmodule

module r_xorfold_gen2 #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [2*(W*K)-1:0] a,
   output logic [2*(W)-1:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_xorfold #(.W(W), .K(K)) u (.a(a[i*(W*K) +: (W*K)]),
      .y(y[i*(W) +: (W)]));
  end
endmodule

module r_xorfold_pair1 #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [2*(W*K)-1:0] a_0,
   output logic [2*(W)-1:0] y_0,
   input  logic [2*((W+1)*(K+1))-1:0] a_1,
   output logic [2*((W+1))-1:0] y_1);
  r_xorfold_gen2 #(.W(W), .K(K)) u0 (.a(a_0),
    .y(y_0));
  r_xorfold_gen2 #(.W(W+1), .K(K+1)) u1 (.a(a_1),
    .y(y_1));
endmodule

module mixlang_vhd_sv_vhd_sv_xorfold_dir_pair_gen_ref
  (input  logic [11:0] a_0,
   output logic [5:0] y_0,
   input  logic [23:0] a_1,
   output logic [7:0] y_1);
  r_xorfold_pair1 #(.W(3), .K(2)) u0 (.a_0(a_0),
    .y_0(y_0),
    .a_1(a_1),
    .y_1(y_1));
endmodule
