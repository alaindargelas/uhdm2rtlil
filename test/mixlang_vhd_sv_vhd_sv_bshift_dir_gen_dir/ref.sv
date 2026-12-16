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

module r_bshift_dir2 #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic [2**SB-1:0] d,
   input  logic [SB-1:0] amt,
   input  logic left,
   output logic [2**SB-1:0] q);
  r_bshift #(.SB(SB), .ROT(ROT)) u0 (.d(d),
    .amt(amt),
    .left(left),
    .q(q));
endmodule

module r_bshift_gen1 #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic [2*(2**SB)-1:0] d,
   input  logic [2*(SB)-1:0] amt,
   input  logic [1:0] left,
   output logic [2*(2**SB)-1:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_bshift_dir2 #(.SB(SB), .ROT(ROT)) u (.d(d[i*(2**SB) +: (2**SB)]),
      .amt(amt[i*(SB) +: (SB)]),
      .left(left[i]),
      .q(q[i*(2**SB) +: (2**SB)]));
  end
endmodule

module mixlang_vhd_sv_vhd_sv_bshift_dir_gen_dir_ref
  (input  logic [15:0] d,
   input  logic [5:0] amt,
   input  logic [1:0] left,
   output logic [15:0] q);
  r_bshift_gen1 #(.SB(3), .ROT(1'b1)) u0 (.d(d),
    .amt(amt),
    .left(left),
    .q(q));
endmodule
