// Issue #2012: the design of #2001 plus a single flop of the mux clock cm
// that captures logic of c0 (y_sf).  Timed as synchronous (sdc_pll_mux.sdc)
// nothing crosses; once the constraints cut c0 from the mux's generated
// clocks cm0 / cm1 (a false path or asynchronous clock groups) every path
// from c0 into cm is a crossing again.

(* blackbox *)
module PLLE2_BASE (
    input  CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKFBOUT, output CLKOUT0, output CLKOUT1, output LOCKED
);
endmodule

(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule

module sdc_pll_mux_cut (
    input  logic clkin,
    input  logic sel,
    input  logic a,
    input  logic b,
    output logic y_dup,
    output logic y_rc,
    output logic y_sf
);
  logic fb, c0, c1, cm, sel_q;
  PLLE2_BASE u_pll (.CLKIN1 (clkin), .CLKFBIN (fb), .CLKFBOUT (fb), .CLKOUT0 (c0),
                    .CLKOUT1 (c1), .LOCKED (), .RST (1'b0), .PWRDWN (1'b0));
  BUFGMUX_CTRL u_mux (.I0 (c0), .I1 (c1), .S (sel_q), .O (cm));

  logic a_q, b_q;
  always_ff @(posedge c0) begin
    sel_q <= sel;
    a_q   <= a;
    b_q   <= b;
  end

  logic [1:0] s1, s2, sb;
  always_ff @(posedge cm) begin
    s1    <= {s1[0], a_q};      // a_q into cm, twice
    s2    <= {s2[0], a_q};
    sb    <= {sb[0], b_q};
    y_dup <= s1[1] ^ s2[1];
    y_rc  <= s1[1] & sb[1];     // a_q and b_q, combined
  end
  always_ff @(posedge cm) y_sf <= a_q & b_q;   // single flop, into logic
endmodule
