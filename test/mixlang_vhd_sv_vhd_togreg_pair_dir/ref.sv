// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_togreg #(parameter int W = 5)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] t,
   output logic [W-1:0] q,
   output logic par);
  always @(posedge clk) for (int k = 0; k < W; k++) q[k] <= rst ? 1'b0 : (q[k] != t[k]);
  always_comb begin par = 0; for (int k = 0; k < W; k++) par = par ^ q[k]; end
endmodule

module r_togreg_dir1 #(parameter int W = 5)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] t,
   output logic [W-1:0] q,
   output logic par);
  r_togreg #(.W(W)) u0 (.clk(clk),
    .rst(rst),
    .t(t),
    .q(q),
    .par(par));
endmodule

module mixlang_vhd_sv_vhd_togreg_pair_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] t_0,
   output logic [2:0] q_0,
   output logic par_0,
   input  logic [3:0] t_1,
   output logic [3:0] q_1,
   output logic par_1);
  r_togreg_dir1 #(.W(3)) u0 (.clk(clk),
    .rst(rst),
    .t(t_0),
    .q(q_0),
    .par(par_0));
  r_togreg_dir1 #(.W(4)) u1 (.clk(clk),
    .rst(rst),
    .t(t_1),
    .q(q_1),
    .par(par_1));
endmodule
