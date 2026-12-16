// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_gray2bin #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  always_comb for (int k = 0; k < W; k++) b[k] = ^(g >> k);
endmodule

module mixlang_vhd_sv_gray2bin_reg_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [8:0] g,
   output logic [8:0] b);
  logic [8:0] c_b;
  r_gray2bin #(.W(9)) u0 (.g(g),
    .b(c_b));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      b <= '0;
    end else begin
      b <= c_b;
    end
endmodule
