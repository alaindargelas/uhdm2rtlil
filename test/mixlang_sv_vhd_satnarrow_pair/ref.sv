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

module mixlang_sv_vhd_satnarrow_pair_ref
  (input  logic [7:0] x_0,
   output logic [4:0] y_0,
   output logic sat_0,
   input  logic [5:0] x_1,
   output logic [3:0] y_1,
   output logic sat_1);
  r_satnarrow #(.WI(8), .WO(5)) u0 (.x(x_0),
    .y(y_0),
    .sat(sat_0));
  r_satnarrow #(.WI(6), .WO(4)) u1 (.x(x_1),
    .y(y_1),
    .sat(sat_1));
endmodule
