// A concatenation / replication operand is self-determined, and a left
// shift's self-determined width is its LEFT operand's (IEEE 1800-2017
// 11.6.1): with P = 8, `{1'b1 << P, 1'b0}` is 2'b00, not 512 (issue #1958).
// Each output takes the shape through a different folder: a port actual
// (Surelog), a continuous assign (UHDM ExprEval), a replication, and a
// concatenation with a signal in it (the reader).  `fit` is a shift whose
// value fits its left operand, which keeps its value.
module sink (input [15:0] in, output [15:0] out);
  assign out = in;
endmodule

module mid #(parameter P = 3) (input b, output [15:0] port, cat, rep, sig, fit);
  sink u({1'b1 << P, 1'b0}, port);
  assign cat = {1'b1 << P, 1'b0};
  assign rep = {2{1'b1 << P}};
  assign sig = {b, 1'b1 << P};
  assign fit = {4'b0001 << 2, 1'b1};
endmodule

module shift_selfdet_concat(input b, output [15:0] port, cat, rep, sig, fit);
  mid #(.P(8)) m(b, port, cat, rep, sig, fit);
endmodule
