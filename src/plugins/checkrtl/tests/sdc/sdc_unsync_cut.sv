// Issue #1952, check 1: an exception over a crossing with no synchronizer.
// b_q captures a_q (clk_a) in clk_b with one flop; s2 is a 2-flop
// synchronizer of c_q (clk_a).
module sdc_unsync_cut (input clk_a, input clk_b, input d, output logic b_q, output logic s2);
  logic a_q, c_q, s1;
  always_ff @(posedge clk_a) begin
    a_q <= d;
    c_q <= ~d;
  end
  always_ff @(posedge clk_b) b_q <= a_q;   // unsynchronized
  always_ff @(posedge clk_b) begin         // synchronized
    s1 <= c_q;
    s2 <= s1;
  end
endmodule
