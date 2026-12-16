// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_popcnt #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [W-1:0] a,
   output logic [CW-1:0] c);
  assign c = CW'($countones(a));
endmodule

module r_popcnt_gen1 #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [2*(W)-1:0] a,
   output logic [2*(CW)-1:0] c);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_popcnt #(.W(W), .CW(CW)) u (.a(a[i*(W) +: (W)]),
      .c(c[i*(CW) +: (CW)]));
  end
endmodule

module mixlang_sv_vhd_sv_popcnt_pair_gen_ref
  (input  logic [11:0] a_0,
   output logic [5:0] c_0,
   input  logic [7:0] a_1,
   output logic [5:0] c_1);
  r_popcnt_gen1 #(.W(6), .CW(3)) u0 (.a(a_0),
    .c(c_0));
  r_popcnt_gen1 #(.W(4), .CW(3)) u1 (.a(a_1),
    .c(c_1));
endmodule
