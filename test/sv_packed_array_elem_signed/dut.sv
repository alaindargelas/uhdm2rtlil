// `p[0]` of `logic signed [3:0][7:0] p [2]` is a whole element: a signed
// packed array (LRM 7.4.6).  `p[0][1]` selects into it: unsigned (LRM 7.4.1,
// 11.8.1) -- it used to take the array's sign (#2316).
module sv_packed_array_elem_signed
  (input logic [7:0] b0,
   output logic e_pk, e_pk_bit);
  logic signed [3:0][7:0] p [2];
  assign p[0] = {b0, b0, b0, b0};
  assign p[1] = '0;
  assign e_pk = (p[0] < 33'sd0);
  assign e_pk_bit = (p[0][1] < 9'sd0);
endmodule
