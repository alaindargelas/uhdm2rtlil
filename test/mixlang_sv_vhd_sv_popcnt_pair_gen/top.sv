module mixlang_sv_vhd_sv_popcnt_pair_gen
  (input  logic [11:0] a_0,
   output logic [5:0] c_0,
   input  logic [7:0] a_1,
   output logic [5:0] c_1);
  popcnt_gen1 #(.W(6), .CW(3)) u0 (.a(a_0),
    .c(c_0));
  popcnt_gen1 #(.W(4), .CW(3)) u1 (.a(a_1),
    .c(c_1));
endmodule
