module acc_dir2 #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   input  logic signed [(W+1)-1:0] d,
   output logic signed [(W+1)+2-1:0] q);
  acc #(.W(W+1)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .d(d),
    .q(q));
endmodule
