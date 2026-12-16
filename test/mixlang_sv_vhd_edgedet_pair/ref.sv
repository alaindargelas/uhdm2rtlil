// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_edgedet #(parameter int W = 4,
    parameter bit RISE = 1'b1)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] x,
   output logic [W-1:0] p);
  logic [W-1:0] h;
  always @(posedge clk or posedge rst)
    if (rst) h <= '0;
    else h <= x;
  always_comb for (int k = 0; k < W; k++) p[k] = RISE ? (x[k] && !h[k]) : (h[k] && !x[k]);
endmodule

module mixlang_sv_vhd_edgedet_pair_ref
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] x_0,
   output logic [2:0] p_0,
   input  logic [1:0] x_1,
   output logic [1:0] p_1);
  r_edgedet #(.W(3), .RISE(1'b1)) u0 (.clk(clk),
    .rst(rst),
    .x(x_0),
    .p(p_0));
  r_edgedet #(.W(2), .RISE(1'b0)) u1 (.clk(clk),
    .rst(rst),
    .x(x_1),
    .p(p_1));
endmodule
