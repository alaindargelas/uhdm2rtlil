// Issue #2001: the design of #1964 with a_q and b_q from c0 crossing into
// the mux clock cm through two flops each, a_q twice.  c0 and cm are one
// family, timed as synchronous: s1 / s2 / sb are pipeline flops of one
// timed path, not synchronizers, so nothing is duplicated (cdcdup) and
// nothing reconverges (reconv) -- as rule cdc already finds no crossing.

(* blackbox *)
module PLLE2_BASE (
    input  CLKIN1, input CLKFBIN, input RST, input PWRDWN,
    output CLKFBOUT, output CLKOUT0, output CLKOUT1, output LOCKED
);
endmodule

(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule

module sdc_pll_mux_sync (
    input  logic clkin,
    input  logic sel,
    input  logic a,
    input  logic b,
    output logic y_dup,
    output logic y_rc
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
endmodule
