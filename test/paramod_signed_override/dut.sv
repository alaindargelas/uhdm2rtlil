// Two overrides with the same bits and different signedness are two
// modules: `12'shFFE` is -2, `12'hFFE` is 4094.  The $paramod name was
// built from the bits alone, so both instances shared the first one's body.
module ul #(parameter P = 4'h3) (input logic [15:0] a, output logic [15:0] y,
                                 output logic n);
  assign y = a + P;
  assign n = (P < 0) ^ a[0];
endmodule

module top(input logic [15:0] a, output logic [15:0] y1, y4,
           output logic n1, n4);
  ul #(.P(12'shFFE)) u1(.a(a), .y(y1), .n(n1));
  ul #(.P(12'hFFE)) u4(.a(a), .y(y4), .n(n4));
endmodule
