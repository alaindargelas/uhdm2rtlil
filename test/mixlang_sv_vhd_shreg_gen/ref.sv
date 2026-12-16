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

module mixlang_sv_vhd_shreg_gen_ref
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] en,
   input  logic [5:0] d,
   output logic [5:0] q);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_shreg #(.W(2), .DEPTH(i+2)) u (.clk(clk),
      .rst(rst),
      .en(en[i]),
      .d(d[i*(2) +: (2)]),
      .q(q[i*(2) +: (2)]));
  end
endmodule
