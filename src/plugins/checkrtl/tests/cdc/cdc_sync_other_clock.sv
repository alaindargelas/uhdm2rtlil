// Issue #1961: a one-flop crossing (clk -> pclk) followed by a synchronizer
// module into a third clock.  The synchronizer is not the second stage of the
// pclk flop: it is clocked by rclk.
(* blackbox *)
module osc (output logic PCLK, output logic RCLK);
endmodule

(* keep_hierarchy *)
module x_sync (input logic clk, input logic d, output logic q);
  logic s1;
  always_ff @(posedge clk) begin s1 <= d; q <= s1; end
endmodule

module cdc_sync_other_clock (input logic clk, input logic d, output logic pclk, output logic y);
  logic rclk, d_q, c_q, r_q;
  osc u_osc (.PCLK(pclk), .RCLK(rclk));
  always_ff @(posedge clk)  d_q <= d;
  always_ff @(posedge pclk) c_q <= d_q;              // clk -> pclk: one flop
  x_sync u_s (.clk(rclk), .d(c_q), .q(r_q));         // then a synchronizer into rclk
  always_ff @(posedge rclk) y <= r_q;
endmodule
