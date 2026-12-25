// IEEE 1800-2023 28.8: a bidirectional pass switch joins two nets both ways.
// It has no RTLIL cell, and it used to be dropped without a word, leaving a
// and b unconnected.  The read is refused by name.
module dut(inout wire a, inout wire b, input logic en, inout wire c, inout wire d);
  tran    t1(a, b);
  tranif1 t2(c, d, en);
endmodule
