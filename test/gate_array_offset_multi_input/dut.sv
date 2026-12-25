// IEEE 1800-2023 28.3.6: gate instance arrays whose range does not start at
// 0, with three inputs, a three-state element and a scalar input broadcast.
// `and h[4:1] (z, a, b, c)` used to stop the read ("Expected port to have
// width 1": bit 4 of a 4-bit vector) and, at [3:0], dropped c.
module dut(input logic [3:0] a, b, c, input logic s, input logic [3:0] en,
           output wire [3:0] z, output wire [3:0] w, output wire [0:3] x,
           output wire [3:0] t);
  and   h[4:1] (z, a, b, c);
  nor   k[7:4] (w, a, s, c);
  xnor  g[0:3] (x, a, b, c);
  bufif1 tb[2:5] (t, a, en);
endmodule
