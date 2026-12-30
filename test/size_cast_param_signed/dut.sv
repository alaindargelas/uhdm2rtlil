// Size casts whose size is a PARAMETER (LRM 6.24.1).
// - `W'(s)` (#2525): a size cast keeps its operand's signedness, so a
//   signed operand sign-extends in a wider context.  Surelog hands the
//   cast over as an unnamed ranged logic_typespec, which read_uhdm took
//   as an unsigned type: z2 was zero-extended.
// - `(W)'(a)` (#2527): a parenthesized size is an int_typespec carrying
//   the size as Cast_to_expr, which read_uhdm ignored and read as
//   `int'(a)`: e was not truncated to W bits.
module size_cast_param_signed #(parameter int W = 6) (
    input  logic signed [3:0] s,
    input  logic        [7:0] a,
    output logic        [9:0] z1,
    output logic        [9:0] z2,
    output logic        [9:0] z3,
    output logic        [9:0] e,
    output logic        [9:0] f);
  assign z1 = 6'(s);
  assign z2 = W'(s);
  assign z3 = (W)'(s);
  assign e  = (W)'(a);
  assign f  = (W - 2)'(a) + W'(a);
endmodule
