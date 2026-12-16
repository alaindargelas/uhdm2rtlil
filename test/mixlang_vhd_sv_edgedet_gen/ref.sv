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

module mixlang_vhd_sv_edgedet_gen_ref
  (input  logic clk,
   input  logic rst,
   input  logic [3:0] x,
   output logic [3:0] p);
  for (genvar i = 0; i < 4; i++) begin : gen_u
    r_edgedet #(.W(1), .RISE((((i) % 2) == 1))) u (.clk(clk),
      .rst(rst),
      .x(x[i*(1) +: (1)]),
      .p(p[i*(1) +: (1)]));
  end
endmodule
