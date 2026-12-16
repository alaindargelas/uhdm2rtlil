// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_lsbidx #(parameter int W = 8,
    parameter int B = 3)
  (input  logic [W-1:0] r,
   output logic [B-1:0] idx,
   output logic vld);
  always_comb begin
    logic found;
    found = 0;
    idx = '0;
    for (int k = 0; k < W; k++)
      if (!found && r[k]) begin idx = B'(k); found = 1; end
    vld = |r;
  end
endmodule

module mixlang_vhd_sv_lsbidx_pair_ref
  (input  logic [7:0] r_0,
   output logic [2:0] idx_0,
   output logic vld_0,
   input  logic [3:0] r_1,
   output logic [1:0] idx_1,
   output logic vld_1);
  r_lsbidx #(.W(8), .B(3)) u0 (.r(r_0),
    .idx(idx_0),
    .vld(vld_0));
  r_lsbidx #(.W(4), .B(2)) u1 (.r(r_1),
    .idx(idx_1),
    .vld(vld_1));
endmodule
