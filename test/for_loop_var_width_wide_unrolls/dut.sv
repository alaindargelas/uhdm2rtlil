// Control for for_loop_var_width_infinite_rejected: `k <= 7` with a 4-bit
// loop variable ends (k reaches 8), so the loop is unrolled as before: y
// counts the ones of a.
module for_loop_var_width_wide_unrolls(input [7:0] a, output reg [3:0] y);
  reg [3:0] k;
  always @* begin
    y = 0;
    for (k = 0; k <= 7; k = k + 1)
      y = y + a[k[2:0]];
  end
endmodule
