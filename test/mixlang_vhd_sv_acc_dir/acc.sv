module acc #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   input  logic signed [W-1:0] d,
   output logic signed [W+2-1:0] q);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q <= '0;
    else if (en) q <= q + d;
endmodule
