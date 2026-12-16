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

module mixlang_vhd_sv_togreg_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic [4:0] t,
   output logic [4:0] q,
   output logic par);
  r_togreg #(.W(5)) u0 (.clk(clk),
    .rst(rst),
    .t(t),
    .q(q),
    .par(par));
endmodule
