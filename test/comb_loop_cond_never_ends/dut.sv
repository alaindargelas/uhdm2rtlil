// A comb `for` whose condition does not bound its loop variable and never
// becomes false: nothing in the body clears `go`, so the loop does not end
// (a simulator hangs on it).  The reader unrolls such a loop only when it
// PROVES the guard of the iteration after the last one is 0; here the guard
// stays 1, so the design is refused by name -- not truncated, and no hang.
module top(input [3:0] a, output reg [3:0] y);
  reg [2:0] i;
  reg go;
  always @* begin
    go = 1;
    y = 0;
    for (i = 0; go; i = i + 1)
      y = y ^ a;
  end
endmodule
