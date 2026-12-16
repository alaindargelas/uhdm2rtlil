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

module r_addk_dir2 #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  r_addk #(.W(W), .K(K+2)) u0 (.a(a),
    .y(y),
    .eqk(eqk));
endmodule

module r_addk_dir1 #(parameter int W = 6,
    parameter int K = -3)
  (input  logic [W-1:0] a,
   output logic [W-1:0] y,
   output logic eqk);
  r_addk_dir2 #(.W(W), .K(K)) u0 (.a(a),
    .y(y),
    .eqk(eqk));
endmodule

module mixlang_vhd_sv_vhd_sv_addk_dir_dir_dir_ref
  (input  logic [4:0] a,
   output logic [4:0] y,
   output logic eqk);
  r_addk_dir1 #(.W(5), .K(-9)) u0 (.a(a),
    .y(y),
    .eqk(eqk));
endmodule
