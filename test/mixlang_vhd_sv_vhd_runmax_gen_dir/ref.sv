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

module r_runmax_dir1 #(parameter int W = 6,
    parameter bit SGN = 1'b0)
  (input  logic clk,
   input  logic rst,
   input  logic clr,
   input  logic [W-1:0] d,
   output logic [W-1:0] m);
  r_runmax #(.W(W), .SGN(!SGN)) u0 (.clk(clk),
    .rst(rst),
    .clr(clr),
    .d(d),
    .m(m));
endmodule

module mixlang_vhd_sv_vhd_runmax_gen_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] clr,
   input  logic [7:0] d,
   output logic [7:0] m);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_runmax_dir1 #(.W(4), .SGN((((i) % 2) == 1))) u (.clk(clk),
      .rst(rst),
      .clr(clr[i]),
      .d(d[i*(4) +: (4)]),
      .m(m[i*(4) +: (4)]));
  end
endmodule
