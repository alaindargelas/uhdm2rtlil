// Ascending (`[0:3]`, `[2:5]`) variables of a generate scope, of a for-generate
// iteration and of an interface instance: every select of one, by bit, part,
// indexed part or variable index, read from inside or through a hierarchical
// name, and bitwise writes, by the declared order: index 0 of [0:3] is the MSB
// (#2317, the generate / interface twin of #2335).
interface ifc; logic [0:3] s; logic [2:5] t; logic [0:3] w; logic [3:0] d; endinterface
module sv_ascending_genscope_iface_select(input logic [3:0] a, input logic [1:0] k, input logic clk,
           output logic ok1, ok2, ok3, ok4, ok5, ok6, ok7, ok8, ok9, ok10, ok11, ok12,
           output logic ok13, ok14, ok15, ok16, ok17, ok18, ok19, ok20);
  ifc i();
  assign i.s = a;
  assign i.t = a;
  // write side, bit by bit: w[0] is the MSB
  assign i.w[0] = a[3];
  assign i.w[1:2] = a[2:1];
  assign i.w[3] = a[0];
  assign i.d = a;
  assign ok1 = i.s[0] == a[3];
  assign ok2 = i.t[2] == a[3] && i.t[5] == a[0];
  assign ok3 = i.t[3:4] == a[2:1];
  assign ok4 = i.s[1+:2] == a[2:1];
  assign ok5 = i.s[k] == a[3-k];
  assign ok6 = i.w == a;
  assign ok7 = i.d[3] == a[3] && i.d[1:0] == a[1:0];
  if (1) begin : gc
    logic [0:3] cv;
    logic [2:5] cw;
    logic [0:3] cx;
    assign cv = a;
    assign cw = a;
    assign cx[0] = a[3];
    assign cx[1:2] = a[2:1];
    assign cx[3] = a[0];
    assign ok8 = cv[0] == a[3] && cw[5] == a[0];
    assign ok9 = cw[3:4] == a[2:1] && cv[1+:2] == a[2:1];
    assign ok10 = cv[k] == a[3-k];
    assign ok11 = cx == a;
  end
  assign ok12 = gc.cv[1] == a[2];
  assign ok13 = gc.cw[5] == a[0] && gc.cw[2] == a[3];
  assign ok14 = gc.cw[3:4] == a[2:1];
  assign ok15 = gc.cv[k] == a[3-k];
  assign ok16 = gc.cx == a && gc.cv == a;
  for (genvar g = 0; g < 2; g++) begin : gf
    logic [0:3] fv;
    logic [3:6] fw;
    assign fv = a;
    always_comb begin fw = '0; fw[3] = a[3]; fw[4:5] = a[2:1]; fw[6] = a[0]; end
  end
  assign ok17 = gf[0].fv[0] == a[3] && gf[1].fv[3] == a[0];
  assign ok18 = gf[1].fw == a && gf[0].fw[3] == a[3];
  assign ok19 = gf[0].fv[1:2] == a[2:1] && gf[1].fw[4:5] == a[2:1];
  logic [0:3] r;
  always_ff @(posedge clk) begin r[0] <= a[3]; r[1:2] <= a[2:1]; r[3] <= a[0]; end
  logic [0:3] rq;
  always_ff @(posedge clk) rq <= a;
  assign ok20 = (r == rq);
endmodule
