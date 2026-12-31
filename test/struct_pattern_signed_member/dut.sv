// A struct assignment pattern member is an assignment-like context: a
// SIGNED value narrower than the member sign-extends.  read_uhdm
// zero-extended it: '{x: a, y: b} with `logic signed [10:0] b` = -37 and
// an int member y read 2011 (#2558, the -vhd2sv translation of a VHDL-2019
// record conversion).  Positional, keyed, default and procedural patterns,
// with an unsigned value for contrast.
module dut(input logic signed [10:0] a, input logic signed [10:0] b,
           input logic [10:0] u,
           output int x_o, output int y_o, output int p_o, output int d_o,
           output int q_o, output int u_o);
  typedef struct packed { int x; int y; } t_rec1;
  typedef struct packed { int y; int x; } t_rec2;
  t_rec1 r1, rp, rd, rq;
  t_rec2 r2;
  struct packed { int s; int t; } ru;
  assign r1 = '{x: a, y: b};
  assign r2 = '{y: r1.y, x: r1.x};
  assign rp = '{a, b};
  assign rd = '{default: b};
  always_comb rq = '{y: a, x: b};
  assign ru = '{s: u, t: b};
  assign x_o = r2.x;
  assign y_o = r2.y;
  assign p_o = rp.y;
  assign d_o = rd.x;
  assign q_o = rq.y;
  assign u_o = ru.s;
endmodule
