module lfsr_dir2 #(parameter int W = 8,
    parameter int TAPS = 184,
    parameter int SEED = 1)
  (input  logic clk,
   input  logic rst_n,
   input  logic ld,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  lfsr #(.W(W), .TAPS(TAPS), .SEED(SEED)) u0 (.clk(clk),
    .rst_n(rst_n),
    .ld(ld),
    .d(d),
    .q(q));
endmodule
