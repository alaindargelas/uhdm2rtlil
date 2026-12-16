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

module r_satadd_pair2 #(parameter int W = 8)
  (input  logic [W-1:0] a_0,
   input  logic [W-1:0] b_0,
   output logic [W-1:0] s_0,
   output logic ovf_0,
   input  logic [(W+1)-1:0] a_1,
   input  logic [(W+1)-1:0] b_1,
   output logic [(W+1)-1:0] s_1,
   output logic ovf_1);
  r_satadd #(.W(W)) u0 (.a(a_0),
    .b(b_0),
    .s(s_0),
    .ovf(ovf_0));
  r_satadd #(.W(W+1)) u1 (.a(a_1),
    .b(b_1),
    .s(s_1),
    .ovf(ovf_1));
endmodule

module r_satadd_dir1 #(parameter int W = 8)
  (input  logic [W-1:0] a_0,
   input  logic [W-1:0] b_0,
   output logic [W-1:0] s_0,
   output logic ovf_0,
   input  logic [(W+1)-1:0] a_1,
   input  logic [(W+1)-1:0] b_1,
   output logic [(W+1)-1:0] s_1,
   output logic ovf_1);
  r_satadd_pair2 #(.W(W)) u0 (.a_0(a_0),
    .b_0(b_0),
    .s_0(s_0),
    .ovf_0(ovf_0),
    .a_1(a_1),
    .b_1(b_1),
    .s_1(s_1),
    .ovf_1(ovf_1));
endmodule

module mixlang_sv_vhd_sv_vhd_satadd_dir_dir_pair_ref
  (input  logic [4:0] a_0,
   input  logic [4:0] b_0,
   output logic [4:0] s_0,
   output logic ovf_0,
   input  logic [5:0] a_1,
   input  logic [5:0] b_1,
   output logic [5:0] s_1,
   output logic ovf_1);
  r_satadd_dir1 #(.W(5)) u0 (.a_0(a_0),
    .b_0(b_0),
    .s_0(s_0),
    .ovf_0(ovf_0),
    .a_1(a_1),
    .b_1(b_1),
    .s_1(s_1),
    .ovf_1(ovf_1));
endmodule
