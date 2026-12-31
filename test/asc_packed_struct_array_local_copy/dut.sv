// A member read of an ASCENDING packed array of packed structs (`el_t
// [0:2]`) filled through a local copy reads the element it names:
// m[0].val is what v[0].val was written.  read_uhdm read the mirrored
// element, m[2 - i] (#2566); the whole-vector read `flat` was right.
// Fixed with #2561 (the outer range taken from the object).  v[1] is
// written member by member: read_verilog crashes on `v[1] = '0;` here.
module dut(input logic [7:0] a0, a1, a2, output logic [7:0] y0, y1, y2, output logic o0, o1,
           output logic [26:0] flat);
  typedef struct packed { logic [7:0] val; logic odd; } el_t;
  typedef el_t [0:2] pipe_t;
  pipe_t m;
  always_comb begin
    pipe_t v;
    v[0].val = a0; v[0].odd = a0[0];
    v[1].odd = 0; v[1].val = a1;
    v[2].val = a2; v[2].odd = 0;
    m = v;
  end
  assign y0 = m[0].val;
  assign y1 = m[1].val;
  assign y2 = m[2].val;
  assign o0 = m[0].odd;
  assign o1 = m[1].odd;
  assign flat = m;
endmodule
