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

module r_bshift_reg1 #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic clk,
   input  logic rst_n,
   input  logic [2**SB-1:0] d,
   input  logic [SB-1:0] amt,
   input  logic left,
   output logic [2**SB-1:0] q);
  logic [2**SB-1:0] c_q;
  r_bshift #(.SB(SB), .ROT(!ROT)) u0 (.d(d),
    .amt(amt),
    .left(left),
    .q(c_q));
  always_ff @(posedge clk)
    if (!rst_n) begin
      q <= '0;
    end else begin
      q <= c_q;
    end
endmodule

module mixlang_sv_vhd_sv_bshift_dir_reg_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [3:0] d,
   input  logic [1:0] amt,
   input  logic left,
   output logic [3:0] q);
  r_bshift_reg1 #(.SB(2), .ROT(1'b0)) u0 (.clk(clk),
    .rst_n(rst_n),
    .d(d),
    .amt(amt),
    .left(left),
    .q(q));
endmodule
