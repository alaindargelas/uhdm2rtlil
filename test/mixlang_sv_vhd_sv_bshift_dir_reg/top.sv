module mixlang_sv_vhd_sv_bshift_dir_reg
  (input  logic clk,
   input  logic rst_n,
   input  logic [3:0] d,
   input  logic [1:0] amt,
   input  logic left,
   output logic [3:0] q);
  bshift_reg1 #(.SB(2), .ROT(1'b0)) u0 (.clk(clk),
    .rst_n(rst_n),
    .d(d),
    .amt(amt),
    .left(left),
    .q(q));
endmodule
