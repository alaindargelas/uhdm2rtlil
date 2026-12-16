// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_bshift #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic [2**SB-1:0] d,
   input  logic [SB-1:0] amt,
   input  logic left,
   output logic [2**SB-1:0] q);
  localparam int W = 2**SB;
  always_comb
    for (int k = 0; k < W; k++) begin
      int src;
      src = left ? k - int'(amt) : k + int'(amt);
      if (ROT) q[k] = d[(src + W) % W];
      else     q[k] = (src >= 0 && src < W) ? d[src < 0 ? 0 : src % W] : 1'b0;
    end
endmodule

module mixlang_sv_vhd_bshift_pair_ref
  (input  logic [7:0] d_0,
   input  logic [2:0] amt_0,
   input  logic left_0,
   output logic [7:0] q_0,
   input  logic [3:0] d_1,
   input  logic [1:0] amt_1,
   input  logic left_1,
   output logic [3:0] q_1);
  r_bshift #(.SB(3), .ROT(1'b1)) u0 (.d(d_0),
    .amt(amt_0),
    .left(left_0),
    .q(q_0));
  r_bshift #(.SB(2), .ROT(1'b0)) u1 (.d(d_1),
    .amt(amt_1),
    .left(left_1),
    .q(q_1));
endmodule
