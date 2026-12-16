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

module r_runmax_dir2 #(parameter int W = 6,
    parameter bit SGN = 1'b0)
  (input  logic clk,
   input  logic rst,
   input  logic clr,
   input  logic [W-1:0] d,
   output logic [W-1:0] m);
  r_runmax #(.W(W), .SGN(SGN)) u0 (.clk(clk),
    .rst(rst),
    .clr(clr),
    .d(d),
    .m(m));
endmodule

module r_runmax_pair1 #(parameter int W = 6,
    parameter bit SGN = 1'b0)
  (input  logic clk,
   input  logic rst,
   input  logic clr_0,
   input  logic [W-1:0] d_0,
   output logic [W-1:0] m_0,
   input  logic clr_1,
   input  logic [(W+1)-1:0] d_1,
   output logic [(W+1)-1:0] m_1);
  r_runmax_dir2 #(.W(W), .SGN(SGN)) u0 (.clk(clk),
    .rst(rst),
    .clr(clr_0),
    .d(d_0),
    .m(m_0));
  r_runmax_dir2 #(.W(W+1), .SGN(!SGN)) u1 (.clk(clk),
    .rst(rst),
    .clr(clr_1),
    .d(d_1),
    .m(m_1));
endmodule

module mixlang_sv_vhd_sv_vhd_runmax_dir_pair_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic clr_0,
   input  logic [4:0] d_0,
   output logic [4:0] m_0,
   input  logic clr_1,
   input  logic [5:0] d_1,
   output logic [5:0] m_1);
  r_runmax_pair1 #(.W(5), .SGN(1'b1)) u0 (.clk(clk),
    .rst(rst),
    .clr_0(clr_0),
    .d_0(d_0),
    .m_0(m_0),
    .clr_1(clr_1),
    .d_1(d_1),
    .m_1(m_1));
endmodule
