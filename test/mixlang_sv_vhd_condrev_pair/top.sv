module mixlang_sv_vhd_condrev_pair
  (input  logic [5:0] d_0,
   input  logic en_0,
   output logic [5:0] q_0,
   input  logic [2:0] d_1,
   input  logic en_1,
   output logic [2:0] q_1);
  condrev #(.W(6)) u0 (.d(d_0),
    .en(en_0),
    .q(q_0));
  condrev #(.W(3)) u1 (.d(d_1),
    .en(en_1),
    .q(q_1));
endmodule
