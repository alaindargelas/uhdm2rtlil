// Issue #1952, check 4: multicycle paths.  a_q -> b_q is a 2-cycle path:
// both load only when the phase counter `ph` is 1 (eduBOS5's pattern).
// c_q -> e_q loads every clock: a multicycle path there is wrong.
module sdc_mcp (input clk, input rst_n, input [7:0] d, output logic [7:0] b_q, output logic [7:0] e_q);
  logic ph;
  logic [7:0] a_q, c_q;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) ph <= 1'b0;
    else ph <= ~ph;
  always_ff @(posedge clk) if (ph) a_q <= d;
  always_ff @(posedge clk) if (ph) b_q <= a_q * a_q;
  always_ff @(posedge clk) c_q <= d;
  always_ff @(posedge clk) e_q <= c_q * c_q;
endmodule
