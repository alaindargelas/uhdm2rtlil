// A function writes SELECTS of a struct member of its local:
// `ret.b[15:8] = ...`, `ret.a[3] = ...`, `ret.b[i*8 +: 8] = ...`,
// `ret.a[j -: 4] = ...`.  Only a path of member NAMES was handled, so each
// of these writes was dropped without a warning and the member kept the
// value copied from `r`.
module func_struct_member_select_write (
    input  logic [15:0] x,
    input  logic [15:0] d,
    input  logic        i,
    input  logic [3:0]  j,
    output logic [15:0] q_const,
    output logic [15:0] q_bit,
    output logic [15:0] q_pos,
    output logic [15:0] q_neg
);
  typedef struct packed { logic [15:0] a; logic [15:0] b; } rec_t;

  function automatic rec_t f_const(rec_t r, logic [15:0] v);
    rec_t ret;
    ret = r;
    ret.b[15:8] = v[15:8];
    return ret;
  endfunction

  function automatic rec_t f_bit(rec_t r, logic [15:0] v);
    rec_t ret;
    ret = r;
    ret.a[3] = v[0];
    return ret;
  endfunction

  function automatic rec_t f_pos(rec_t r, logic [15:0] v, logic k);
    rec_t ret;
    ret = r;
    ret.b[k*8 +: 8] = v[7:0];
    return ret;
  endfunction

  function automatic rec_t f_neg(rec_t r, logic [15:0] v, logic [3:0] k);
    rec_t ret;
    ret = r;
    if (k >= 4'd3) ret.a[k -: 4] = v[3:0];
    return ret;
  endfunction

  rec_t r0;
  assign r0 = '{a: x, b: ~x};

  rec_t r_const, r_bit, r_pos, r_neg;
  assign r_const = f_const(r0, d);
  assign r_bit   = f_bit(r0, d);
  assign r_pos   = f_pos(r0, d, i);
  assign r_neg   = f_neg(r0, d, j);

  assign q_const = r_const.b;
  assign q_bit   = r_bit.a;
  assign q_pos   = r_pos.b;
  assign q_neg   = r_neg.a;
endmodule
