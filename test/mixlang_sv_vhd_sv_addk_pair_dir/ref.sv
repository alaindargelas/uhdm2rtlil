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

module r_addk_dir1 #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  r_addk #(.W(W), .K(K-1)) u0 (.a(a),
    .y(y),
    .eqk(eqk));
endmodule

module mixlang_sv_vhd_sv_addk_pair_dir_ref
  (input  logic [4:0] a_0,
   output logic [4:0] y_0,
   output logic eqk_0,
   input  logic [3:0] a_1,
   output logic [3:0] y_1,
   output logic eqk_1);
  r_addk_dir1 #(.W(5), .K(-17)) u0 (.a(a_0),
    .y(y_0),
    .eqk(eqk_0));
  r_addk_dir1 #(.W(4), .K(5)) u1 (.a(a_1),
    .y(y_1),
    .eqk(eqk_1));
endmodule
