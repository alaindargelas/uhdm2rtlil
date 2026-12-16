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

module mixlang_vhd_sv_satnarrow_gen_ref
  (input  logic signed [13:0] x,
   output logic signed [7:0] y,
   output logic [1:0] sat);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_satnarrow #(.WI(7), .WO(4)) u (.x(x[i*(7) +: (7)]),
      .y(y[i*(4) +: (4)]),
      .sat(sat[i]));
  end
endmodule
