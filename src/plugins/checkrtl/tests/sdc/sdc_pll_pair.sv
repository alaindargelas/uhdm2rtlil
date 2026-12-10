// Two PLLs on one input clock (#1988): their outputs are one clock family,
// timed as synchronous unless the constraints cut them.  sdc_pll_pair
// synchronizes its crossing from clk_a into clk_b; sdc_pll_pair_logic
// takes it into logic with no synchronizer.
(* blackbox *)
module PLLE2_BASE #(parameter real CLKIN1_PERIOD = 0.0, parameter int CLKFBOUT_MULT = 5,
    parameter int CLKOUT0_DIVIDE = 1, parameter int DIVCLK_DIVIDE = 1) (
    input CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKOUT0, output CLKFBOUT, output LOCKED);
endmodule
module sdc_pll_pair (input logic clk, input logic d, output logic q);
  logic fb_a, fb_b, clk_a, clk_b;
  PLLE2_BASE #(.CLKIN1_PERIOD(5.0), .CLKFBOUT_MULT(5), .CLKOUT0_DIVIDE(10)) u_pll_a (
      .CLKIN1(clk), .CLKFBIN(fb_a), .RST(1'b0), .PWRDWN(1'b0), .CLKOUT0(clk_a), .CLKFBOUT(fb_a), .LOCKED());
  PLLE2_BASE #(.CLKIN1_PERIOD(5.0), .CLKFBOUT_MULT(5), .CLKOUT0_DIVIDE(8)) u_pll_b (
      .CLKIN1(clk), .CLKFBIN(fb_b), .RST(1'b0), .PWRDWN(1'b0), .CLKOUT0(clk_b), .CLKFBOUT(fb_b), .LOCKED());
  logic a_q, s1, s2;
  always_ff @(posedge clk_a) a_q <= d;
  always_ff @(posedge clk_b) begin s1 <= a_q; s2 <= s1; end
  assign q = s2;
endmodule
module sdc_pll_pair_logic (input logic clk, input logic d, output logic q);
  logic fb_a, fb_b, clk_a, clk_b;
  PLLE2_BASE #(.CLKIN1_PERIOD(5.0), .CLKFBOUT_MULT(5), .CLKOUT0_DIVIDE(10)) u_pll_a (
      .CLKIN1(clk), .CLKFBIN(fb_a), .RST(1'b0), .PWRDWN(1'b0), .CLKOUT0(clk_a), .CLKFBOUT(fb_a), .LOCKED());
  PLLE2_BASE #(.CLKIN1_PERIOD(5.0), .CLKFBOUT_MULT(5), .CLKOUT0_DIVIDE(8)) u_pll_b (
      .CLKIN1(clk), .CLKFBIN(fb_b), .RST(1'b0), .PWRDWN(1'b0), .CLKOUT0(clk_b), .CLKFBOUT(fb_b), .LOCKED());
  logic a_q, s1, s2;
  always_ff @(posedge clk_a) a_q <= d;
  always_ff @(posedge clk_b) begin s1 <= a_q & d; s2 <= s1; end
  assign q = s2;
endmodule
