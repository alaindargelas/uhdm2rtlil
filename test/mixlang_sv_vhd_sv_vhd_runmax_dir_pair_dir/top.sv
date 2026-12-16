module mixlang_sv_vhd_sv_vhd_runmax_dir_pair_dir
  (input  logic clk,
   input  logic rst,
   input  logic clr_0,
   input  logic [4:0] d_0,
   output logic [4:0] m_0,
   input  logic clr_1,
   input  logic [5:0] d_1,
   output logic [5:0] m_1);
  runmax_pair1 #(.W(5), .SGN(1'b1)) u0 (.clk(clk),
    .rst(rst),
    .clr_0(clr_0),
    .d_0(d_0),
    .m_0(m_0),
    .clr_1(clr_1),
    .d_1(d_1),
    .m_1(m_1));
endmodule
