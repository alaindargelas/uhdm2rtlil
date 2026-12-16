module bshift_gen1 #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic [2*(2**SB)-1:0] d,
   input  logic [2*(SB)-1:0] amt,
   input  logic [1:0] left,
   output logic [2*(2**SB)-1:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    bshift_dir2 #(.SB(SB), .ROT(ROT)) u (.d(d[i*(2**SB) +: (2**SB)]),
      .amt(amt[i*(SB) +: (SB)]),
      .left(left[i]),
      .q(q[i*(2**SB) +: (2**SB)]));
  end
endmodule
