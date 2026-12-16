module togreg #(parameter int W = 5)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] t,
   output logic [W-1:0] q,
   output logic par);
  always_ff @(posedge clk)
    if (rst) q <= '0; else q <= q ^ t;
  assign par = ^q;
endmodule
