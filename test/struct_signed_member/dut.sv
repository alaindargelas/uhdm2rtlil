// A struct member is as signed as its declared type when selected (LRM
// 7.2.1): `logic signed [3:0] lhs` of a packed struct holding 4'b1000 is -8,
// so 6'(rq.lhs) is 6'b111000 and rq.lhs < rq.rhs for rhs = 0.  read_uhdm
// read every SystemVerilog member unsigned: 6'b001000 and false (#2553).
// Also: an unsigned member of a SIGNED packed struct, a member of an array
// element, a nested member, a byte member, and an unpacked struct.
module dut(input logic signed [3:0] a, b, input logic [7:0] c,
           output logic signed [5:0] y, output logic n,
           output logic [5:0] yu, output logic signed [5:0] ye, yn, yb, yup,
           output logic ne, nb);
  typedef struct packed {
    logic signed [3:0] lhs;
    logic signed [3:0] rhs;
  } req_t;
  typedef struct packed signed {
    logic [3:0] u;
    logic [3:0] v;
  } sreq_t;
  typedef struct packed { req_t r; logic [1:0] tag; } outer_t;
  typedef struct packed { byte bb; logic [3:0] pad; } bt_t;
  typedef struct { logic signed [3:0] s; logic [3:0] t; } up_t;
  req_t rq;
  sreq_t sq;
  req_t [1:0] ra;
  outer_t o;
  bt_t bt;
  up_t up;
  assign rq = '{lhs: a, rhs: b};
  assign sq = {a, b};
  assign ra[0] = '{lhs: b, rhs: a};
  assign ra[1] = '{lhs: a, rhs: b};
  assign o = '{r: rq, tag: 2'b01};
  assign bt = '{bb: c, pad: 4'h0};
  always_comb begin
    up.s = a;
    up.t = b;
  end
  assign y   = 6'(rq.lhs);
  assign n   = rq.lhs < rq.rhs;
  assign yu  = 6'(sq.u);                  // unsigned: zero-extended
  assign ye  = 6'(ra[1].lhs);
  assign ne  = ra[1].lhs < ra[0].lhs;
  assign yn  = 6'(o.r.lhs);
  assign yb  = 6'(bt.bb);
  assign nb  = bt.bb < 0;
  assign yup = 6'(up.s);
endmodule
