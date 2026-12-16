// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_popcnt #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [W-1:0] a,
   output logic [CW-1:0] c);
  assign c = CW'($countones(a));
endmodule

module mixlang_vhd_sv_popcnt_pair_ref
  (input  logic [7:0] a_0,
   output logic [3:0] c_0,
   input  logic [4:0] a_1,
   output logic [2:0] c_1);
  r_popcnt #(.W(8), .CW(4)) u0 (.a(a_0),
    .c(c_0));
  r_popcnt #(.W(5), .CW(3)) u1 (.a(a_1),
    .c(c_1));
endmodule
