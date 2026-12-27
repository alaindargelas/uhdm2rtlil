// An `int` / `integer` port with a default, or an `int` a flop drives, is
// read where it is used, not as its declaration initializer (#2475; Surelog
// #4914: getValue folded every reduced reference to such a variable into
// its initializer, so `.li(li + 1)`, `.li(v)`, `assign z = lj` and the
// child's `assign o = li` all read constants).  A const int still folds.
module int_port_default_not_tied_c2 (input int li, output int o);
  assign o = li;
endmodule
module int_port_default_not_tied (input int li = 0, input int lj = 5,
    input integer lk = 6, input logic [2:0] r3 = 3'b000, input logic clk,
    output int y, output int z, output int w, output int q, output integer r,
    output int k, output logic e);
  int v = 7;
  const int K = 3;
  always_ff @(posedge clk) v <= lj;
  int_port_default_not_tied_c2 dut (.li(li + 1), .o(y));
  int_port_default_not_tied_c2 dut2 (.li(v), .o(q));
  assign z = lj;
  assign w = v;
  assign r = lk;
  assign k = K;
  assign e = (li == $signed(r3));
endmodule
