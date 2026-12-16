module mixlang_sv_vhd_acc_pair
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   input  logic [3:0] d_0,
   output logic [5:0] q_0,
   input  logic en_1,
   input  logic [5:0] d_1,
   output logic [7:0] q_1);
  acc #(.W(4)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en_0),
    .d(d_0),
    .q(q_0));
  acc #(.W(6)) u1 (.clk(clk),
    .rst_n(rst_n),
    .en(en_1),
    .d(d_1),
    .q(q_1));
endmodule
