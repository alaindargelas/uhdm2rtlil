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

module r_clampsgn_dir1 #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [W-1:0] x,
   output logic signed [W-1:0] y,
   output logic hit);
  r_clampsgn #(.W(W), .LIM(LIM)) u0 (.x(x),
    .y(y),
    .hit(hit));
endmodule

module mixlang_vhd_sv_vhd_clampsgn_reg_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic signed [5:0] x,
   output logic signed [5:0] y,
   output logic hit);
  logic signed [5:0] c_y;
  logic c_hit;
  r_clampsgn_dir1 #(.W(6), .LIM(20)) u0 (.x(x),
    .y(c_y),
    .hit(c_hit));
  always_ff @(posedge clk)
    if (rst) begin
      y <= '0;
      hit <= '0;
    end else begin
      y <= c_y;
      hit <= c_hit;
    end
endmodule
