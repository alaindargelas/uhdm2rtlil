// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_lfsr #(parameter int W = 8,
    parameter int TAPS = 184,
    parameter int SEED = 1)
  (input  logic clk,
   input  logic rst_n,
   input  logic ld,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  always @(posedge clk) begin
    if (!rst_n) q <= SEED;
    else if (ld) q <= d;
    else begin
      logic fb;
      fb = 0;
      for (int k = 0; k < W; k++) if ((TAPS >> k) & 1) fb ^= q[k];
      q <= (q << 1) | W'(fb);
    end
  end
endmodule

module mixlang_sv_vhd_lfsr_pair_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic ld_0,
   input  logic [7:0] d_0,
   output logic [7:0] q_0,
   input  logic ld_1,
   input  logic [4:0] d_1,
   output logic [4:0] q_1);
  r_lfsr #(.W(8), .TAPS(184), .SEED(1)) u0 (.clk(clk),
    .rst_n(rst_n),
    .ld(ld_0),
    .d(d_0),
    .q(q_0));
  r_lfsr #(.W(5), .TAPS(20), .SEED(9)) u1 (.clk(clk),
    .rst_n(rst_n),
    .ld(ld_1),
    .d(d_1),
    .q(q_1));
endmodule
