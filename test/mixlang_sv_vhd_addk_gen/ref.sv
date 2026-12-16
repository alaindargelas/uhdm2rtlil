// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_addk #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  always_comb begin
    int kk;
    kk = ((K % (1 << W)) + (1 << W)) % (1 << W);
    y = W'(int'(a) + kk);
    eqk = int'(a) == kk;
  end
endmodule

module mixlang_sv_vhd_addk_gen_ref
  (input  logic [11:0] a,
   output logic [11:0] y,
   output logic [2:0] eqk);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_addk #(.W(4), .K(3*i-4)) u (.a(a[i*(4) +: (4)]),
      .y(y[i*(4) +: (4)]),
      .eqk(eqk[i]));
  end
endmodule
