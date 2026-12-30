// A bit / part-select of an ASCENDING unpacked-array element (#2519):
// `logic [0:3] a [2]; a[0][0]` is the element's LEFT bit (its MSB).  The
// element-bit map took a range starting at 0 as already 0-based and
// selected the rightmost bit, writes and reads alike.
module asc_elem_bit_select (
    input  logic       clk,
    input  logic [1:0] d,
    input  logic       e,
    output logic [0:3] r0,
    output logic [0:3] r1,
    output logic       b0,
    output logic [1:0] b1);
  logic [0:3] a [2];
  logic [0:3] c [2];
  assign a[0][0]   = e;
  assign a[0][1:2] = d;
  assign a[0][3]   = ~e;
  assign a[1]      = {e, d, e};
  always_ff @(posedge clk) begin
    c[0][0]   <= d[0];
    c[0][2:3] <= d;
    c[0][1]   <= e;
    c[1]      <= {d, d};
  end
  assign r0 = a[0];
  assign r1 = c[0];
  assign b0 = a[1][1];
  assign b1 = c[1][0:1];
endmodule
