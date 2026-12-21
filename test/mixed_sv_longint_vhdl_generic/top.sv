// An SV longint parameter on a VHDL integer generic (#2336): the default
// 2**36 and the override 2**37 are two modules, not one.
module mixed_sv_longint_vhdl_generic (input longint x, output logic ok0, ok1);
  localparam longint G1 = 64'd1 << 37;
  longint s0, s1;
  wide u0 (.x(x), .s(s0));
  wide #(.G(G1)) u1 (.x(x), .s(s1));
  assign ok0 = (x < 0 || x >= (64'd1<<40)) || s0 == x + (64'd1<<36);
  assign ok1 = (x < 0 || x >= (64'd1<<40)) || s1 == x + G1;
endmodule
