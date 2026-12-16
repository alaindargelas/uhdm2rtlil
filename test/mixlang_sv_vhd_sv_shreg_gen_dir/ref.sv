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

module r_shreg_dir1 #(parameter int W = 4,
    parameter int DEPTH = 3)
  (input  logic clk,
   input  logic rst,
   input  logic en,
   input  logic [W-1:0] d,
   output logic [W-1:0] q);
  r_shreg #(.W(W), .DEPTH(DEPTH+1)) u0 (.clk(clk),
    .rst(rst),
    .en(en),
    .d(d),
    .q(q));
endmodule

module mixlang_sv_vhd_sv_shreg_gen_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] en,
   input  logic [3:0] d,
   output logic [3:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_shreg_dir1 #(.W(2), .DEPTH(i+2)) u (.clk(clk),
      .rst(rst),
      .en(en[i]),
      .d(d[i*(2) +: (2)]),
      .q(q[i*(2) +: (2)]));
  end
endmodule
