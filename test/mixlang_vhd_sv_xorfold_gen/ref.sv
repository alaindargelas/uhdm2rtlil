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

module mixlang_vhd_sv_xorfold_gen_ref
  (input  logic [23:0] a,
   output logic [7:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_xorfold #(.W(4), .K(3)) u (.a(a[i*(12) +: (12)]),
      .y(y[i*(4) +: (4)]));
  end
endmodule
