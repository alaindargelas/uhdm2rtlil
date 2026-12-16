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

module mixlang_sv_vhd_togreg_gen_ref
  (input  logic clk,
   input  logic rst,
   input  logic [5:0] t,
   output logic [5:0] q,
   output logic [1:0] par);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_togreg #(.W(3)) u (.clk(clk),
      .rst(rst),
      .t(t[i*(3) +: (3)]),
      .q(q[i*(3) +: (3)]),
      .par(par[i]));
  end
endmodule
