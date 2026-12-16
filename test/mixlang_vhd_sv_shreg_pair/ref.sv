// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_shreg #(parameter int W = 4,
    parameter int DEPTH = 3)
  (input  logic clk,
   input  logic rst,
   input  logic en,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  logic [W*DEPTH-1:0] line;
  always @(posedge clk)
    if (rst) line <= 0;
    else if (en) line <= {line[W*(DEPTH-1)-1:0], d};
  assign q = line[W*DEPTH-1 -: W];
endmodule

module mixlang_vhd_sv_shreg_pair_ref
  (input  logic clk,
   input  logic rst,
   input  logic en_0,
   input  logic [2:0] d_0,
   output logic [2:0] q_0,
   input  logic en_1,
   input  logic [3:0] d_1,
   output logic [3:0] q_1);
  r_shreg #(.W(3), .DEPTH(2)) u0 (.clk(clk),
    .rst(rst),
    .en(en_0),
    .d(d_0),
    .q(q_0));
  r_shreg #(.W(4), .DEPTH(4)) u1 (.clk(clk),
    .rst(rst),
    .en(en_1),
    .d(d_1),
    .q(q_1));
endmodule
