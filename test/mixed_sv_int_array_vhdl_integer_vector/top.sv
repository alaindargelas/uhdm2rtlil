// An SV int unpacked array (3 x 32) at a VHDL integer_vector port (3 x 64):
// each element is sign-extended in and truncated out on its own (#2312).
module mixed_sv_int_array_vhdl_integer_vector
  (input  logic signed [7:0] a, b, c,
   output int sum,
   output logic check_1, check_2, check_3);
  int v [0:2];
  int r [0:2];
  assign v[0] = a;
  assign v[1] = b;
  assign v[2] = c;
  vsum u (.v(v), .sum(sum), .r(r));
  assign check_1 = (sum == a + b + c);
  assign check_2 = (r[0] == 2 * c) && (r[2] == 2 * a);
  assign check_3 = (r[1] == 2 * b);
endmodule
