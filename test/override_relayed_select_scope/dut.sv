// An override RELAYED through an intermediate instance, outside any generate
// scope (#2603): `pflop #(.ResetValue(ResetValues[k]))` passes
// `.ResetValue(ResetValue)` on to gflop.  Surelog leaves the select unfolded
// and hands gflop a COPY of it whose parent is pflop's param_assign, so the
// value is written in dut's scope, two levels up.  Folded in pflop's or
// gflop's own scope, `ResetValues` is not found (the read stopped) or reads
// the flop's own ResetValue; the two flops shared one
// $paramod\gflop\Width=1 and both reset to 0.
module gflop #(parameter int Width = 1, parameter logic [Width-1:0] ResetValue = 0) (
    input clk_i, input rst_ni, input [Width-1:0] d_i,
    output logic [Width-1:0] q_o, output logic [Width-1:0] rv_o);
  always_ff @(posedge clk_i or negedge rst_ni)
    if (!rst_ni) q_o <= ResetValue;
    else q_o <= d_i;
  assign rv_o = ResetValue;
endmodule

module pflop #(parameter int Width = 1, parameter logic [Width-1:0] ResetValue = 0) (
    input clk_i, input rst_ni, input [Width-1:0] d_i,
    output logic [Width-1:0] q_o, output logic [Width-1:0] rv_o);
  gflop #(.ResetValue(ResetValue), .Width(Width)) u_impl (.*);
endmodule

module dut #(parameter int Width = 1, parameter logic [Width-1:0] ResetValue = '0) (
    input clk_i, input rst_ni, input [1:0] d_i,
    output logic [1:0] q_o, output logic [1:0] rv_o);
  localparam logic [1:0][Width-1:0] ResetValues = {{Width{1'b1}} - ResetValue, ResetValue};
  pflop #(.Width(Width), .ResetValue(ResetValues[1])) u_hi (
    .clk_i, .rst_ni, .d_i(d_i[1]), .q_o(q_o[1]), .rv_o(rv_o[1]));
  pflop #(.Width(Width), .ResetValue(ResetValues[0])) u_lo (
    .clk_i, .rst_ni, .d_i(d_i[0]), .q_o(q_o[0]), .rv_o(rv_o[0]));
endmodule
