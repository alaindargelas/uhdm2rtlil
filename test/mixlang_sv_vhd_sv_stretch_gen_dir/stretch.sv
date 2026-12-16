module stretch #(parameter int N = 3,
    parameter int CB = 2)
  (input  logic clk,
   input  logic rst_n,
   input  logic x,
   output logic y);
  logic [CB-1:0] cnt;
  always_ff @(posedge clk)
    if (!rst_n) cnt <= '0;
    else if (x) cnt <= CB'(N);
    else if (cnt != 0) cnt <= cnt - 1'b1;
  assign y = x | (cnt != 0);
endmodule
