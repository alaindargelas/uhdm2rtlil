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

module r_edgedet_gen1 #(parameter int W = 4)
  (input  logic clk,
   input  logic rst,
   input  logic [2*(W)-1:0] x,
   output logic [2*(W)-1:0] p);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_edgedet #(.W(W), .RISE((((i) % 2) == 1))) u (.clk(clk),
      .rst(rst),
      .x(x[i*(W) +: (W)]),
      .p(p[i*(W) +: (W)]));
  end
endmodule

module mixlang_vhd_sv_vhd_edgedet_dir_gen_ref
  (input  logic clk,
   input  logic rst,
   input  logic [3:0] x,
   output logic [3:0] p);
  r_edgedet_gen1 #(.W(2)) u0 (.clk(clk),
    .rst(rst),
    .x(x),
    .p(p));
endmodule
