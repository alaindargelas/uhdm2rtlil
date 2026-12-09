// Issue #1964: a BUFGMUX_CTRL of two outputs of one PLL.  The mux, both
// outputs and the PLL's input clock are one family: timed as synchronous.
(* blackbox *)
module PLLE2_BASE (
    input  CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKFBOUT, output CLKOUT0, output CLKOUT1, output LOCKED
);
endmodule

(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule

module sdc_pll_mux (
    input  logic clkin,
    input  logic sel,
    input  logic d,
    output logic y_mux,
    output logic y_c1
);
  logic fb, c0, c1, cm, sel_q, a_q;
  PLLE2_BASE u_pll (.CLKIN1 (clkin), .CLKFBIN (fb), .CLKFBOUT (fb), .CLKOUT0 (c0),
                    .CLKOUT1 (c1), .LOCKED (), .RST (1'b0), .PWRDWN (1'b0));
  BUFGMUX_CTRL u_mux (.I0 (c0), .I1 (c1), .S (sel_q), .O (cm));
  always_ff @(posedge c0) begin
    a_q   <= d;
    sel_q <= sel;
  end
  always_ff @(posedge cm) y_mux <= a_q;  // c0 -> the mux of c0 and c1
  always_ff @(posedge c1) y_c1 <= a_q;   // c0 -> c1
endmodule
