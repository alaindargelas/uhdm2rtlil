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

module mixlang_vhd_sv_clampsgn_dir_ref
  (input  logic signed [7:0] x,
   output logic signed [7:0] y,
   output logic hit);
  r_clampsgn #(.W(8), .LIM(100)) u0 (.x(x),
    .y(y),
    .hit(hit));
endmodule
