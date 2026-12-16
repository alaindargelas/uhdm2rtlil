// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_gray2bin #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  always_comb for (int k = 0; k < W; k++) b[k] = ^(g >> k);
endmodule

module r_gray2bin_pair1 #(parameter int W = 6)
  (input  logic [W-1:0] g_0,
   output logic [W-1:0] b_0,
   input  logic [(2*W)-1:0] g_1,
   output logic [(2*W)-1:0] b_1);
  r_gray2bin #(.W(W)) u0 (.g(g_0),
    .b(b_0));
  r_gray2bin #(.W(2*W)) u1 (.g(g_1),
    .b(b_1));
endmodule

module mixlang_sv_vhd_sv_gray2bin_reg_pair_ref
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] g_0,
   output logic [2:0] b_0,
   input  logic [5:0] g_1,
   output logic [5:0] b_1);
  logic [2:0] c_b_0;
  logic [5:0] c_b_1;
  r_gray2bin_pair1 #(.W(3)) u0 (.g_0(g_0),
    .b_0(c_b_0),
    .g_1(g_1),
    .b_1(c_b_1));
  always_ff @(posedge clk)
    if (rst) begin
      b_0 <= '0;
      b_1 <= '0;
    end else begin
      b_0 <= c_b_0;
      b_1 <= c_b_1;
    end
endmodule
