// Issues #1966, #1967: a PLL fed by an output of another PLL (through a BUFG,
// the usual cascade).  Its outputs are derived clocks too, synchronous to each
// other and to the clock of the first PLL.
(* blackbox *)
module PLLE2_BASE (
    input  CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKFBOUT, output CLKOUT0, output CLKOUT1, output LOCKED
);
endmodule

(* blackbox *)
module BUFG (input I, output O);
endmodule

module sdc_pll_cascade (
    input  logic clkin,
    input  logic d,
    output logic y
);
  logic fb1, fb2, c1_u, c1, c2a, c2b, a_q, b_q;
  PLLE2_BASE u_pll1 (.CLKIN1 (clkin), .CLKFBIN (fb1), .CLKFBOUT (fb1), .CLKOUT0 (c1_u),
                     .CLKOUT1 (), .LOCKED (), .RST (1'b0), .PWRDWN (1'b0));
  BUFG u_bufg (.I (c1_u), .O (c1));
  PLLE2_BASE u_pll2 (.CLKIN1 (c1), .CLKFBIN (fb2), .CLKFBOUT (fb2), .CLKOUT0 (c2a),
                     .CLKOUT1 (c2b), .LOCKED (), .RST (1'b0), .PWRDWN (1'b0));
  always_ff @(posedge c1) a_q <= d;
  always_ff @(posedge c2a) b_q <= a_q;  // c1 -> c2a: an output of the second PLL
  always_ff @(posedge c2b) y <= b_q;    // c2a -> c2b: two outputs of the second PLL
endmodule
