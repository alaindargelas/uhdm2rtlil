// A loop the width of its variable makes endless: k is 3 bits, so `k <= 7`
// holds for every value it can take, k + 1 wraps 7 to 0 and the loop never
// ends.  Verilator 5.054 refuses it (%Warning-INFINITELOOP "condition always
// true"); slang exhausts its unroll limit.  The reader must refuse it too,
// not unroll it eight times.
module for_loop_var_width_infinite_rejected(input [7:0] a, output reg [3:0] y);
  reg [2:0] k;
  always @* begin
    y = 0;
    for (k = 0; k <= 7; k = k + 1)
      y = y + a[k];
  end
endmodule
