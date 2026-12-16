module mskeq_pair1 #(parameter int W = 6)
  (input  logic [W-1:0] a_0,
   input  logic [W-1:0] b_0,
   input  logic [W-1:0] m_0,
   output logic eq_0,
   output logic [W-1:0] diff_0,
   input  logic [(W+2)-1:0] a_1,
   input  logic [(W+2)-1:0] b_1,
   input  logic [(W+2)-1:0] m_1,
   output logic eq_1,
   output logic [(W+2)-1:0] diff_1);
  mskeq #(.W(W)) u0 (.a(a_0),
    .b(b_0),
    .m(m_0),
    .eq(eq_0),
    .diff(diff_0));
  mskeq #(.W(W+2)) u1 (.a(a_1),
    .b(b_1),
    .m(m_1),
    .eq(eq_1),
    .diff(diff_1));
endmodule
