// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_clampsgn #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [W-1:0] x,
   output logic signed [W-1:0] y,
   output logic hit);
  always_comb begin
    int v;
    v = int'(x);
    hit = (v > LIM) | (v < -LIM);
    if (v > LIM) v = LIM;
    if (v < -LIM) v = -LIM;
    y = W'(v);
  end
endmodule

module mixlang_sv_vhd_clampsgn_gen_ref
  (input  logic [17:0] x,
   output logic [17:0] y,
   output logic [2:0] hit);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_clampsgn #(.W(6), .LIM(7+5*i)) u (.x(x[i*(6) +: (6)]),
      .y(y[i*(6) +: (6)]),
      .hit(hit[i]));
  end
endmodule
