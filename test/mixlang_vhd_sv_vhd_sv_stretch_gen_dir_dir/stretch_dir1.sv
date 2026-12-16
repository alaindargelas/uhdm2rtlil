module stretch_dir1 #(parameter int N = 3,
    parameter int CB = 2)
  (input  logic clk,
   input  logic rst_n,
   input  logic x,
   output logic y);
  stretch_dir2 #(.N(N), .CB(CB)) u0 (.clk(clk),
    .rst_n(rst_n),
    .x(x),
    .y(y));
endmodule
