module mixlang_sv_vhd_lfsr_pair
  (input  logic clk,
   input  logic rst_n,
   input  logic ld_0,
   input  logic [7:0] d_0,
   output logic [7:0] q_0,
   input  logic ld_1,
   input  logic [4:0] d_1,
   output logic [4:0] q_1);
  lfsr #(.W(8), .TAPS(184), .SEED(1)) u0 (.clk(clk),
    .rst_n(rst_n),
    .ld(ld_0),
    .d(d_0),
    .q(q_0));
  lfsr #(.W(5), .TAPS(20), .SEED(9)) u1 (.clk(clk),
    .rst_n(rst_n),
    .ld(ld_1),
    .d(d_1),
    .q(q_1));
endmodule
