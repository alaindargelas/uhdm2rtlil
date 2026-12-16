// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_addk #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  always_comb begin
    int kk;
    kk = ((K % (1 << W)) + (1 << W)) % (1 << W);
    y = W'(int'(a) + kk);
    eqk = int'(a) == kk;
  end
endmodule

module mixlang_vhd_sv_addk_reg_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [5:0] a,
   output logic [5:0] y,
   output logic eqk);
  logic [5:0] c_y;
  logic c_eqk;
  r_addk #(.W(6), .K(-3)) u0 (.a(a),
    .y(c_y),
    .eqk(c_eqk));
  always_ff @(posedge clk)
    if (!rst_n) begin
      y <= '0;
      eqk <= '0;
    end else begin
      y <= c_y;
      eqk <= c_eqk;
    end
endmodule
