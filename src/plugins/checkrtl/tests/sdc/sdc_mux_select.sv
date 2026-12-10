// A cut to the select of a clock multiplexer whose select comes from a
// register of the clock of one input (#1990).  sdc_mux_select uses
// BUFGMUX_CTRL, read from its checkrtl model; sdc_mux_select_rtl the same
// multiplexer written in the design, which is no primitive.
(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule
module glitchless_mux (input I0, input I1, input S, output O);
  logic s0_m, s0, s1_m, s1, en0, en1;
  always_ff @(posedge I0) begin s0_m <= S; s0 <= s0_m; end
  always_ff @(posedge I1) begin s1_m <= S; s1 <= s1_m; end
  always_latch if (!I0) en0 = ~s0;
  always_latch if (!I1) en1 = s1;
  assign O = (I0 & en0) | (I1 & en1);
endmodule
module sdc_mux_select (input clk_a, input clk_b, input sel, input d, output logic q);
  logic sel_q, sel_reg, clk;
  always_ff @(posedge clk_a) sel_q   <= sel;
  always_ff @(posedge clk_a) sel_reg <= sel_q;
  BUFGMUX_CTRL u_mux (.I0(clk_a), .I1(clk_b), .S(sel_reg), .O(clk));
  always_ff @(posedge clk) q <= d;
endmodule
module sdc_mux_select_rtl (input clk_a, input clk_b, input sel, input d, output logic q);
  logic sel_q, sel_reg, clk;
  always_ff @(posedge clk_a) sel_q   <= sel;
  always_ff @(posedge clk_a) sel_reg <= sel_q;
  glitchless_mux u_mux (.I0(clk_a), .I1(clk_b), .S(sel_reg), .O(clk));
  always_ff @(posedge clk) q <= d;
endmodule
