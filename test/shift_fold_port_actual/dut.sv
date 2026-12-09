// HardFloat roundAnyRawFNToRecFN (black_parrot): a port actual ORs a
// parameterized `1'b1 << P` into a P+1-bit slice.  Surelog folds the shift
// in the port actual; folded at 64 bits, it made the whole actual 64 bits
// wide and the instance was marked as resized (`in:64`), which checkrtl
// portwidth reported as a truncation.  By the LRM the actual is P+1 bits.
module lowmask #(parameter W = 1) (input [W-1:0] in, output [W-1:0] out);
  assign out = ~in;
endmodule

module rnd #(parameter P = 3) (input [P+1:0] e, input p, output [P:0] o);
  lowmask #(P + 1) u(e[P:0] | (p ? 1'b1 << P : 1'b0), o);
endmodule

module shift_fold_port_actual(input [9:0] e, input p, output [8:0] o);
  rnd #(.P(8)) r(e, p, o);
endmodule
