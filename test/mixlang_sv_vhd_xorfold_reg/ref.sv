// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_xorfold #(parameter int W = 4,
    parameter int K = 3)
  (input  logic [W*K-1:0] a,
   output logic [W-1:0] y);
  always_comb for (int j = 0; j < W; j++) begin
    y[j] = 0;
    for (int k = 0; k < K; k++) y[j] = y[j] ^ a[k*W + j];
  end
endmodule

module mixlang_sv_vhd_xorfold_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [11:0] a,
   output logic [2:0] y);
  logic [2:0] c_y;
  r_xorfold #(.W(3), .K(4)) u0 (.a(a),
    .y(c_y));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule
