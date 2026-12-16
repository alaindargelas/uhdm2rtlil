module acc_pair1 #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   input  logic signed [W-1:0] d_0,
   output logic signed [W+2-1:0] q_0,
   input  logic en_1,
   input  logic signed [(W-1)-1:0] d_1,
   output logic signed [(W-1)+2-1:0] q_1);
  acc #(.W(W)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en_0),
    .d(d_0),
    .q(q_0));
  acc #(.W(W-1)) u1 (.clk(clk),
    .rst_n(rst_n),
    .en(en_1),
    .d(d_1),
    .q(q_1));
endmodule
