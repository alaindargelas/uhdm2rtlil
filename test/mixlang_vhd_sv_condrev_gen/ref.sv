// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_condrev #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  always_comb for (int k = 0; k < W; k++) q[k] = en ? d[W-1-k] : d[k];
endmodule

module mixlang_vhd_sv_condrev_gen_ref
  (input  logic [7:0] d,
   input  logic [1:0] en,
   output logic [7:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_condrev #(.W(4)) u (.d(d[i*(4) +: (4)]),
      .en(en[i]),
      .q(q[i*(4) +: (4)]));
  end
endmodule
