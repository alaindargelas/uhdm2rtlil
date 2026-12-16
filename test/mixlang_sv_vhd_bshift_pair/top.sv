module mixlang_sv_vhd_bshift_pair
  (input  logic [7:0] d_0,
   input  logic [2:0] amt_0,
   input  logic left_0,
   output logic [7:0] q_0,
   input  logic [3:0] d_1,
   input  logic [1:0] amt_1,
   input  logic left_1,
   output logic [3:0] q_1);
  bshift #(.SB(3), .ROT(1'b1)) u0 (.d(d_0),
    .amt(amt_0),
    .left(left_0),
    .q(q_0));
  bshift #(.SB(2), .ROT(1'b0)) u1 (.d(d_1),
    .amt(amt_1),
    .left(left_1),
    .q(q_1));
endmodule
