// An `int unsigned` variable (LRM 6.11.3) is unsigned: widened, it is
// zero-extended, and it compares unsigned.  It was imported as a signed
// wire (a built-in int), so `w = u` read 40'hfffffffff0.
module int_unsigned_var_extend (
  input  logic [3:0]  d,
  output logic        o,
  output logic [39:0] w,
  output logic [39:0] ws
);
  int unsigned u = 32'hFFFFFFF0;
  int          s = 32'hFFFFFFF0;
  assign o  = u > {28'd0, d};
  assign w  = u;
  assign ws = s;
endmodule
