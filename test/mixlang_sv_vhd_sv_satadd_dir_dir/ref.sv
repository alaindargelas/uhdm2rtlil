// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_satadd #(parameter int W = 8)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic [W-1:0] s,
   output logic ovf);
  always_comb begin
    longint unsigned sum;
    sum = longint'(a) + longint'(b);
    ovf = sum >= (64'd1 << W);
    s = ovf ? ~W'(0) : W'(sum);
  end
endmodule

module r_satadd_dir1 #(parameter int W = 8)
  (input  logic [(W+1)-1:0] a,
   input  logic [(W+1)-1:0] b,
   output logic [(W+1)-1:0] s,
   output logic ovf);
  r_satadd #(.W(W+1)) u0 (.a(a),
    .b(b),
    .s(s),
    .ovf(ovf));
endmodule

module mixlang_sv_vhd_sv_satadd_dir_dir_ref
  (input  logic [4:0] a,
   input  logic [4:0] b,
   output logic [4:0] s,
   output logic ovf);
  r_satadd_dir1 #(.W(4)) u0 (.a(a),
    .b(b),
    .s(s),
    .ovf(ovf));
endmodule
