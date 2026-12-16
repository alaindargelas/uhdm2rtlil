module togreg_dir1 #(parameter int W = 5)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] t,
   output logic [W-1:0] q,
   output logic par);
  togreg #(.W(W)) u0 (.clk(clk),
    .rst(rst),
    .t(t),
    .q(q),
    .par(par));
endmodule
