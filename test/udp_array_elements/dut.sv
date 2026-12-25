// IEEE 1800-2023 28.3.6 / 29: an ARRAY of user-defined primitive instances.
// A 1-bit terminal (s, clk) goes to every instance; an N-bit one is split,
// the rightmost index taking bit 0.  Both arrays used to be dropped without
// a word, leaving y and q undriven.
primitive mux2_udp(output y, input s, input a, input b);
  table
  // s a b : y
     0 0 ? : 0;
     0 1 ? : 1;
     1 ? 0 : 0;
     1 ? 1 : 1;
  endtable
endprimitive

primitive dff_udp(output reg q, input d, input clk);
  table
  // d clk : q : q+
     0 (01) : ? : 0;
     1 (01) : ? : 1;
     ? (?0) : ? : -;
     * ?    : ? : -;
  endtable
endprimitive

module dut(input logic clk, input logic s, input logic [3:0] a, b,
           input logic [1:0] d, output wire [3:0] y, output wire [1:0] q);
  mux2_udp m[4:1] (y, s, a, b);
  dff_udp  f[0:1] (q, d, clk);
endmodule
