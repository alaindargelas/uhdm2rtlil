module satadd_pair2 #(parameter int W = 8)
  (input  logic [W-1:0] a_0,
   input  logic [W-1:0] b_0,
   output logic [W-1:0] s_0,
   output logic ovf_0,
   input  logic [(W+1)-1:0] a_1,
   input  logic [(W+1)-1:0] b_1,
   output logic [(W+1)-1:0] s_1,
   output logic ovf_1);
  satadd #(.W(W)) u0 (.a(a_0),
    .b(b_0),
    .s(s_0),
    .ovf(ovf_0));
  satadd #(.W(W+1)) u1 (.a(a_1),
    .b(b_1),
    .s(s_1),
    .ovf(ovf_1));
endmodule
