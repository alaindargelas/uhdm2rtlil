module edgedet #(parameter int W = 4,
    parameter bit RISE = 1'b1)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] x,
   output logic [W-1:0] p);
  logic [W-1:0] prev;
  always_ff @(posedge clk or posedge rst)
    if (rst) prev <= '0; else prev <= x;
  assign p = RISE ? (x & ~prev) : (prev & ~x);
endmodule
