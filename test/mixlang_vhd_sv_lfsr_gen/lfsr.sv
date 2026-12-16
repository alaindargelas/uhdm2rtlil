module lfsr #(parameter int W = 8,
    parameter int TAPS = 184,
    parameter int SEED = 1)
  (input  logic clk,
   input  logic rst_n,
   input  logic ld,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  localparam logic [W-1:0] MASK = W'(TAPS);
  always_ff @(posedge clk)
    if (!rst_n) q <= W'(SEED);
    else if (ld) q <= d;
    else q <= {q[W-2:0], ^(q & MASK)};
endmodule
