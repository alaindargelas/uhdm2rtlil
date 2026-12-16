module mixlang_sv_vhd_sv_modcnt_pair_dir
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   output logic [3:0] q_0,
   output logic wrap_0,
   input  logic en_1,
   output logic [2:0] q_1,
   output logic wrap_1);
  modcnt_dir1 #(.W(4), .M(9)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en_0),
    .q(q_0),
    .wrap(wrap_0));
  modcnt_dir1 #(.W(3), .M(5)) u1 (.clk(clk),
    .rst_n(rst_n),
    .en(en_1),
    .q(q_1),
    .wrap(wrap_1));
endmodule
