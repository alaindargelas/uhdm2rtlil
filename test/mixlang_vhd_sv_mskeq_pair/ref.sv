// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_mskeq #(parameter int W = 6)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] m,
   output logic eq,
   output logic [W-1:0] diff);
  always_comb begin
    eq = 1;
    for (int k = 0; k < W; k++) begin
      diff[k] = m[k] && (a[k] != b[k]);
      if (diff[k]) eq = 0;
    end
  end
endmodule

module mixlang_vhd_sv_mskeq_pair_ref
  (input  logic [5:0] a_0,
   input  logic [5:0] b_0,
   input  logic [5:0] m_0,
   output logic eq_0,
   output logic [5:0] diff_0,
   input  logic [2:0] a_1,
   input  logic [2:0] b_1,
   input  logic [2:0] m_1,
   output logic eq_1,
   output logic [2:0] diff_1);
  r_mskeq #(.W(6)) u0 (.a(a_0),
    .b(b_0),
    .m(m_0),
    .eq(eq_0),
    .diff(diff_0));
  r_mskeq #(.W(3)) u1 (.a(a_1),
    .b(b_1),
    .m(m_1),
    .eq(eq_1),
    .diff(diff_1));
endmodule
