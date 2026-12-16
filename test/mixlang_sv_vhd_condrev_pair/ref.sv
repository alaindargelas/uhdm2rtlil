// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_condrev #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  always_comb for (int k = 0; k < W; k++) q[k] = en ? d[W-1-k] : d[k];
endmodule

module mixlang_sv_vhd_condrev_pair_ref
  (input  logic [5:0] d_0,
   input  logic en_0,
   output logic [5:0] q_0,
   input  logic [2:0] d_1,
   input  logic en_1,
   output logic [2:0] q_1);
  r_condrev #(.W(6)) u0 (.d(d_0),
    .en(en_0),
    .q(q_0));
  r_condrev #(.W(3)) u1 (.d(d_1),
    .en(en_1),
    .q(q_1));
endmodule
