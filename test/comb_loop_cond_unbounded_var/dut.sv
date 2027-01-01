// A comb `for` whose condition does not bound its loop variable
// (povik/sv-elab#157, variant v2): `done == 0` decides when it ends, and the
// body always sets `done` by the time i reaches 0.  The reader used to log
// "Cannot unroll for loop in comb context (complex bounds)" and DROP the
// loop, so n stayed 7 for every a.  The second block's `j != 4` is a
// condition of the same kind (no <, <=, > or >= on j), dropped the same way.
module top(input [7:0] a, output reg [2:0] n, output reg [3:0] m);
  reg [2:0] i;
  reg done;
  always @* begin
    done = 0;
    n = 7;
    for (i = 6; done == 0; i = i - 1) begin
      if (a[i+1] != a[i]) begin
        n = 6 - i;
        done = 1;
      end else if (i == 0) begin
        n = 7;
        done = 1;
      end
    end
  end
  always_comb begin
    m = 0;
    for (int j = 0; j != 4; j++)
      m = m + a[j];
  end
endmodule
