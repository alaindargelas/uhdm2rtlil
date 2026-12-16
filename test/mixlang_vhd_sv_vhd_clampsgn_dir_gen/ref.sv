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

module r_clampsgn_gen1 #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [2*(W)-1:0] x,
   output logic signed [2*(W)-1:0] y,
   output logic [1:0] hit);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_clampsgn #(.W(W), .LIM(LIM+i)) u (.x(x[i*(W) +: (W)]),
      .y(y[i*(W) +: (W)]),
      .hit(hit[i]));
  end
endmodule

module mixlang_vhd_sv_vhd_clampsgn_dir_gen_ref
  (input  logic [11:0] x,
   output logic [11:0] y,
   output logic [1:0] hit);
  r_clampsgn_gen1 #(.W(6), .LIM(10)) u0 (.x(x),
    .y(y),
    .hit(hit));
endmodule
