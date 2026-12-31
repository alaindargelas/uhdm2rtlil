// A keyed index in an assignment pattern into a packed array with an
// ASCENDING range: index 0 of `[0:3]` is the most significant element
// (LRM 7.4.1), so `'{0: a, ...}` puts `a` in the HIGH bits (#2545).
module dut(input logic [1:0] a, input logic [1:0] b, input logic [2:0] c,
           output logic [7:0] o, output logic [7:0] q, output logic [8:0] r);
  logic [0:3][1:0] p;
  logic [3:0][1:0] d;        // descending: index 0 is the LOW element
  logic [0:2][2:0] e;
  assign p = '{0: a, 2: b, default: 2'b00};
  assign d = '{0: a, 2: b, default: 2'b11};
  assign e = '{1: c, default: ~c};
  assign o = p;
  assign q = d;
  assign r = e;
endmodule
