// A member read m[i].val of an ASCENDING packed array of packed structs
// (`el_t [0:2]`) reads element i: element 0 is the leftmost, at the MSBs.
// read_uhdm took m[2 - i] for a module variable (its writes were placed
// right), so m[0].val read a2 (#2561).  Also a non-zero-based [1:3]
// array, a dynamic index, a local of the always_comb, and the descending
// form for contrast.
module dut(input logic [7:0] a0, a1, a2, input logic [1:0] k,
           output logic [7:0] y0, y2, yk, yl, yd0, yn1, yn3, ynk,
           output logic [26:0] flat);
  typedef struct packed { logic [7:0] val; logic odd; } el_t;
  typedef el_t [0:2] pipe_t;
  pipe_t m;
  el_t [2:0] md;
  el_t [1:3] mn;
  always_comb begin
    pipe_t v;
    v[0].val = a0; v[0].odd = 0;
    v[1] = '0; v[1].val = a1;
    v[2].val = a2; v[2].odd = 1;
    m = v;
    yl = v[1].val;
  end
  always_comb begin
    md[0] = '{val: a0, odd: 1'b0};
    md[1] = '{val: a1, odd: 1'b0};
    md[2] = '{val: a2, odd: 1'b0};
    mn[1] = '{val: a0, odd: 1'b1};
    mn[2] = '{val: a1, odd: 1'b1};
    mn[3] = '{val: a2, odd: 1'b1};
  end
  assign y0 = m[0].val;
  assign y2 = m[2].val;
  assign yk = (k < 3) ? m[k].val : 8'h00;
  assign yd0 = md[0].val;
  assign yn1 = mn[1].val;
  assign yn3 = mn[3].val;
  assign ynk = (k != 0) ? mn[k].val : 8'h00;
  assign flat = m;
endmodule
