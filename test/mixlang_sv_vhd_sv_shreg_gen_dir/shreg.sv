module shreg #(parameter int W = 4,
    parameter int DEPTH = 3)
  (input  logic clk,
   input  logic rst,
   input  logic en,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  logic [W-1:0] s [DEPTH];
  always_ff @(posedge clk)
    if (rst) for (int k = 0; k < DEPTH; k++) s[k] <= '0;
    else if (en) begin
      s[0] <= d;
      for (int k = 1; k < DEPTH; k++) s[k] <= s[k-1];
    end
  assign q = s[DEPTH-1];
endmodule
