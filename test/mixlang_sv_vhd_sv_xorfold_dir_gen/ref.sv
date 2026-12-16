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

module r_xorfold_gen1 #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [3*(W*K)-1:0] a,
   output logic [3*(W)-1:0] y);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_xorfold #(.W(W), .K(K)) u (.a(a[i*(W*K) +: (W*K)]),
      .y(y[i*(W) +: (W)]));
  end
endmodule

module mixlang_sv_vhd_sv_xorfold_dir_gen_ref
  (input  logic [17:0] a,
   output logic [5:0] y);
  r_xorfold_gen1 #(.W(2), .K(3)) u0 (.a(a),
    .y(y));
endmodule
