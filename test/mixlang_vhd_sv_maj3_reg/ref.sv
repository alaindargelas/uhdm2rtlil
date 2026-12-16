// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_maj3 #(parameter int W = 4)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] c,
   output logic [W-1:0] y);
  always_comb for (int k = 0; k < W; k++) y[k] = (int'(a[k]) + int'(b[k]) + int'(c[k])) >= 2;
endmodule

module mixlang_vhd_sv_maj3_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [3:0] a,
   input  logic [3:0] b,
   input  logic [3:0] c,
   output logic [3:0] y);
  logic [3:0] c_y;
  r_maj3 #(.W(4)) u0 (.a(a),
    .b(b),
    .c(c),
    .y(c_y));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule
