module runmax #(parameter int W = 6,
    parameter bit SGN = 1'b0)
  (input  logic clk,
   input  logic rst,
   input  logic clr,
   input  logic [W-1:0] d,
   output logic [W-1:0] m);
  logic bigger;
  assign bigger = SGN ? ($signed(d) > $signed(m)) : (d > m);
  always_ff @(posedge clk or posedge rst)
    if (rst) m <= '0;
    else if (clr || bigger) m <= d;
endmodule
