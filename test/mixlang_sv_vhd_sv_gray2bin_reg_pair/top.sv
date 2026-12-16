module mixlang_sv_vhd_sv_gray2bin_reg_pair
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] g_0,
   output logic [2:0] b_0,
   input  logic [5:0] g_1,
   output logic [5:0] b_1);
  logic [2:0] c_b_0;
  logic [5:0] c_b_1;
  gray2bin_pair1 #(.W(3)) u0 (.g_0(g_0),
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
