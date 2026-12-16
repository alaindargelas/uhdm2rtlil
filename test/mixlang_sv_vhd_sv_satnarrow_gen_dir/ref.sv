// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_satnarrow #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  always_comb begin
    int v;
    v = int'(x);
    sat = v >= (1 << (WO-1)) || v < -(1 << (WO-1));
    if (v >= (1 << (WO-1))) v = (1 << (WO-1)) - 1;
    if (v < -(1 << (WO-1))) v = -(1 << (WO-1));
    y = WO'(v);
  end
endmodule

module r_satnarrow_dir1 #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  r_satnarrow #(.WI(WI), .WO(WO)) u0 (.x(x),
    .y(y),
    .sat(sat));
endmodule

module mixlang_sv_vhd_sv_satnarrow_gen_dir_ref
  (input  logic [11:0] x,
   output logic [7:0] y,
   output logic [1:0] sat);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_satnarrow_dir1 #(.WI(6), .WO(4)) u (.x(x[i*(6) +: (6)]),
      .y(y[i*(4) +: (4)]),
      .sat(sat[i]));
  end
endmodule
