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

module mixlang_vhd_sv_lfsr_gen_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] ld,
   input  logic [11:0] d,
   output logic [11:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_lfsr #(.W(6), .TAPS(33), .SEED(i+5)) u (.clk(clk),
      .rst_n(rst_n),
      .ld(ld[i]),
      .d(d[i*(6) +: (6)]),
      .q(q[i*(6) +: (6)]));
  end
endmodule
