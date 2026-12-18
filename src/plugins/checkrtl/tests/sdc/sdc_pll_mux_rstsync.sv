// Issue #2236: a reset synchronized in the mux clock cm (two outputs of one
// PLL through BUFGMUX_CTRL) and used by a flop of c0.  The constraints time
// c0 and cm as one family, so the release from cm to c0 is a timed path, as
// rule cdc already takes it (#1964, #2001): rstsync has nothing to report.

(* blackbox *)
module PLLE2_BASE (
    input  CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKFBOUT, output CLKOUT0, output CLKOUT1, output LOCKED
);
endmodule

(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule

module sdc_pll_mux_rstsync (
    input  logic clkin,
    input  logic sel,
    input  logic rst_in,
    input  logic d,
    output logic q
);
  logic fb, c0, c1, cm, sel_q;
  PLLE2_BASE u_pll (.CLKIN1 (clkin), .CLKFBIN (fb), .CLKFBOUT (fb), .CLKOUT0 (c0),
                    .CLKOUT1 (c1), .LOCKED (), .RST (1'b0), .PWRDWN (1'b0));
  BUFGMUX_CTRL u_mux (.I0 (c0), .I1 (c1), .S (sel_q), .O (cm));
  always_ff @(posedge c0) sel_q <= sel;

  logic [1:0] rs;                       // reset synchronizer, in cm
  always_ff @(posedge cm or posedge rst_in)
    if (rst_in) rs <= 2'b11;
    else        rs <= {rs[0], 1'b0};

  always_ff @(posedge c0 or posedge rs[1])  // a flop of c0, reset by it
    if (rs[1]) q <= 1'b0;
    else       q <= q ^ d;
endmodule
