module modcnt #(parameter int W = 4,
    parameter int M = 10)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   output logic [W-1:0] q,
   output logic wrap);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q <= '0;
    else if (en) q <= (q == W'(M - 1)) ? '0 : q + 1'b1;
  assign wrap = en && (q == W'(M - 1));
endmodule
