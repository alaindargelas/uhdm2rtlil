// IEEE 1800-2023 29.5: a LEVEL-sensitive sequential UDP (a latch).  Its table
// is not lowered, and the instance used to be skipped with only a warning,
// leaving q undriven.  The read is refused by name; the edge-sensitive twin
// is lrm_udp_sequential.
primitive latch_udp(output reg q, input en, input d);
  table
  // en d : q : q+
     1  0 : ? : 0;
     1  1 : ? : 1;
     0  ? : ? : -;
  endtable
endprimitive

module dut(input logic en, input logic d, output wire q);
  latch_udp l0(q, en, d);
endmodule
