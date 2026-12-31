// A relational operator's operands are signed among themselves (LRM
// 11.8.2): the unsigned context around the comparison sees only its 1-bit
// result.  Inside an unsigned ?: arm, `int'(s) == int'(a) + 1` (both sides
// signed) zero-extended int'(a) in the 64-bit sum, so -15 == -16 + 1 read
// false (#2555).  Also <, !=, the compare under a bitwise & with an
// unsigned bit, under an unsigned sum, and in a procedural ?:.
module dut(input logic signed [5:0] a, input logic signed [6:0] s, input logic sel, u,
           output logic c1, c2, c3, c4, c5, c6, c7, output logic [1:0] c8, output logic c9);
  assign c1 = sel ? 1'b1 : (int'(s) == int'(a) + 1);
  assign c2 = sel ? 1'b1 : (int'(s) == int'(a));
  assign c3 = int'(s) == int'(a) + 1;
  assign c4 = sel ? 1'b1 : (s == int'(a) + 1);
  assign c5 = sel ? 1'b0 : (int'(s) < int'(a) + 2);
  assign c6 = sel ? 1'b1 : (int'(s) != int'(a) + 1);
  assign c7 = u & (int'(s) > int'(a));
  assign c8 = 2'(u) + 2'(int'(s) >= int'(a) + 1);
  always_comb c9 = sel ? 1'b0 : (int'(s) <= int'(a) + 1);
endmodule
