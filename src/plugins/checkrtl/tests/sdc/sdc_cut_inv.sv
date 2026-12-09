// Issue #1965: the select of a clock mux through an inverter (Xilinx's PCIe
// pipe_clock: .S0 (!pclk_sel)).  One inverter of one flop cannot glitch, and
// a cut on the mux's select pin still ends at the model's first flops.
(* blackbox *)
module BUFGMUX_CTRL (input I0, input I1, input S, output O);
endmodule

module sdc_cut_inv (
    input  logic clk_a,
    input  logic clk_b,
    input  logic clk_c,
    input  logic sel,
    input  logic d,
    output logic y_flop,
    output logic y_inv
);
  logic sel_q, clk_f, clk_i;
  always_ff @(posedge clk_c) sel_q <= sel;
  BUFGMUX_CTRL u_flop (.I0 (clk_a), .I1 (clk_b), .S (sel_q),  .O (clk_f));
  BUFGMUX_CTRL u_inv  (.I0 (clk_a), .I1 (clk_b), .S (~sel_q), .O (clk_i));
  always_ff @(posedge clk_f) y_flop <= d;
  always_ff @(posedge clk_i) y_inv <= d;
endmodule
