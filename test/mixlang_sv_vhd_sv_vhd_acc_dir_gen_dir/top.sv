module mixlang_sv_vhd_sv_vhd_acc_dir_gen_dir
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] en,
   input  logic [9:0] d,
   output logic [13:0] q);
  acc_gen1 #(.W(4)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .d(d),
    .q(q));
endmodule
