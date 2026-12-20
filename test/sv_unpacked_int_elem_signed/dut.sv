// An element of an unpacked array of a signed type is a signed value
// (LRM 7.4.6), unlike a bit-select of a vector (LRM 11.8.1): `r[0] == 2*c`
// sign-extends c (#2312, #2316).  Controls: an unsigned array's element and
// a bit of a signed vector stay unsigned; a mixed-sign compare is unsigned;
// a function-local array shadows a same-named module array, both ways.
module sv_unpacked_int_elem_signed
  (input logic signed [7:0] c,
   input int i0,
   input logic [7:0] b0,
   input logic signed [7:0] p,
   input logic [31:0] w,
   output logic e_int, e_byte, e_uns, e_bit, e_md, e_mix, e_fn, e_fn_mod);
  int r [0:2];
  logic signed [7:0] s [0:1];
  logic [7:0] u [0:1];
  int m [2][3];
  logic [7:0] q [0:1];
  assign r[0] = i0; assign r[1] = 0; assign r[2] = 0;
  assign s[0] = b0; assign s[1] = 0;
  assign u[0] = b0; assign u[1] = 0;
  assign q[0] = b0; assign q[1] = 0;
  always_comb begin
    for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) m[i][j] = 0;
    m[0][1] = i0;
  end
  assign e_int  = (r[0] < c);          // signed: -256 < -128
  assign e_byte = (s[0] < 16'sd0);     // signed element: 8'h80 is negative
  assign e_uns  = (u[0] < 16'sd0);     // unsigned element: never negative
  assign e_bit  = (p[0] < 2'sb00);     // a bit-select is unsigned: never < 0
  assign e_md   = (m[0][1] < c);       // an element of a 2-D int array: signed
  assign e_mix  = (r[0] < w);          // an unsigned operand: unsigned compare
  // A function-local UNSIGNED `r` shadows the module's int r ...
  function automatic logic f(input logic [7:0] x);
    logic [7:0] r [0:1];
    r[0] = x; r[1] = 0;
    return r[0] < 9'sd0;
  endfunction
  // ... and a function-local SIGNED `q` the module's unsigned q.
  function automatic logic g(input logic [7:0] x);
    logic signed [7:0] q [0:1];
    q[0] = x; q[1] = 0;
    return q[0] < 9'sd0;
  endfunction
  assign e_fn = f(b0);
  assign e_fn_mod = g(b0) && !(q[0] < 9'sd0);
endmodule
