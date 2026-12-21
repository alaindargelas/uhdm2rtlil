// A bit-select / part-select of a module-level ASCENDING variable (logic [0:7])
// selects by the declared range (#2335): c[0] is the MSB, as for a port.
// Driven by a submodule's output port, by a continuous assignment, and
// written by bit and part selects in a process.
module src (input logic [7:0] a, output logic [0:7] o);
  assign o = a;
endmodule
module sv_ascending_var_select (input logic [7:0] a, input logic [2:0] i, output logic ok1, ok2, ok3, ok4, ok5, ok6, ok7, ok8);
  logic [0:7] c, d, e, f;
  logic [3:10] g;
  src u (.a(a), .o(c));
  assign d = a;
  always_comb begin
    e = '0;
    e[0] = a[0];
    e[1:2] = a[2:1];
  end
  assign f[0:3] = a[3:0];
  assign f[4:7] = a[7:4];
  assign g = a;
  assign ok1 = (c[0] == a[7]) && (c[7] == a[0]);
  assign ok2 = (d[0] == a[7]) && (d[1:2] == a[6:5]);
  assign ok3 = (c[i] == a[7-i]);
  assign ok4 = (e[0] == a[0]) && (e[1] == a[2]) && (e[2] == a[1]) && e[3:7] == 0 && e == {a[0], a[2], a[1], 5'b0};
  assign ok5 = (f == {a[3:0], a[7:4]}) && f[0] == a[3];
  assign ok6 = (d[2 +: 2] == a[5:4]) && (d[5 -: 3] == a[4:2]);
  assign ok7 = (g[3] == a[7]) && (g[10] == a[0]) && g[4:5] == a[6:5];
  assign ok8 = (c == a) && (d == a);
endmodule
