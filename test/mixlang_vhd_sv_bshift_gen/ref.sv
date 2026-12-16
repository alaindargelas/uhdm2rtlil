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

module mixlang_vhd_sv_bshift_gen_ref
  (input  logic [7:0] d,
   input  logic [3:0] amt,
   input  logic [1:0] left,
   output logic [7:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_bshift #(.SB(2), .ROT((((i) % 2) == 1))) u (.d(d[i*(4) +: (4)]),
      .amt(amt[i*(2) +: (2)]),
      .left(left[i]),
      .q(q[i*(4) +: (4)]));
  end
endmodule
