module modcnt_dir1 #(parameter int W = 4,
    parameter int M = 10)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   output logic [W-1:0] q,
   output logic wrap);
  modcnt_dir2 #(.W(W), .M(M)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .q(q),
    .wrap(wrap));
endmodule
