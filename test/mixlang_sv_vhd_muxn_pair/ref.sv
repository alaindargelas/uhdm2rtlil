// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_muxn #(parameter int W = 4,
    parameter int B = 2)
  (input  logic [W*2**B-1:0] d,
   input  logic [B-1:0] s,
   output logic [W-1:0] y);
  always_comb begin
    y = 'x;
    for (int k = 0; k < 2**B; k++) if (s == k) y = d[k*W +: W];
  end
endmodule

module mixlang_sv_vhd_muxn_pair_ref
  (input  logic [15:0] d_0,
   input  logic [1:0] s_0,
   output logic [3:0] y_0,
   input  logic [23:0] d_1,
   input  logic [2:0] s_1,
   output logic [2:0] y_1);
  r_muxn #(.W(4), .B(2)) u0 (.d(d_0),
    .s(s_0),
    .y(y_0));
  r_muxn #(.W(3), .B(3)) u1 (.d(d_1),
    .s(s_1),
    .y(y_1));
endmodule
