// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_runmax #(parameter int W = 6,
    parameter bit SGN = 1'b0)
  (input  logic clk,
   input  logic rst,
   input  logic clr,
   input  logic [W-1:0] d,
   output logic [W-1:0] m);
  // offset-binary: flipping the sign bit makes a signed order unsigned
  wire [W-1:0] dk = SGN ? (d ^ (1 << (W-1))) : d;
  wire [W-1:0] mk = SGN ? (m ^ (1 << (W-1))) : m;
  always @(posedge clk or posedge rst)
    if (rst) m <= 0;
    else if (clr || dk > mk) m <= d;
endmodule

module mixlang_vhd_sv_runmax_pair_ref
  (input  logic clk,
   input  logic rst,
   input  logic clr_0,
   input  logic [5:0] d_0,
   output logic [5:0] m_0,
   input  logic clr_1,
   input  logic [4:0] d_1,
   output logic [4:0] m_1);
  r_runmax #(.W(6), .SGN(1'b0)) u0 (.clk(clk),
    .rst(rst),
    .clr(clr_0),
    .d(d_0),
    .m(m_0));
  r_runmax #(.W(5), .SGN(1'b1)) u1 (.clk(clk),
    .rst(rst),
    .clr(clr_1),
    .d(d_1),
    .m(m_1));
endmodule
