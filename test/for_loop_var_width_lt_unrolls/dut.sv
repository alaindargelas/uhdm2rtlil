// Control for for_loop_var_width_infinite_rejected: the same 3-bit loop
// variable with `k < 7` ends (k reaches 7), so the loop is unrolled as before:
// y counts the ones of a[6:0].
module for_loop_var_width_lt_unrolls(input [7:0] a, output reg [3:0] y);
  reg [2:0] k;
  always @* begin
    y = 0;
    for (k = 0; k < 7; k = k + 1)
      y = y + a[k];
  end
endmodule
