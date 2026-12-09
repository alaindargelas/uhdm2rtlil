// Issue #1952, check 1: an exception over a crossing that starts at a static
// register is right.  mode_q is written only by its reset; cfg_q is a
// configuration register the designer declares quasi-static; live_q changes
// every clock.  All three are captured in clk_b with one flop.
module sdc_static_cut (input clk_a, input clk_b, input rst_n, input [3:0] d, input we,
                       output logic [3:0] m_b, output logic [3:0] c_b, output logic [3:0] l_b);
  logic [3:0] mode_q, live_q;
  (* checkrtl_static *) logic [3:0] cfg_q;
  always_ff @(posedge clk_a or negedge rst_n)
    if (!rst_n) mode_q <= 4'h5;
    else mode_q <= mode_q;
  always_ff @(posedge clk_a) if (we) cfg_q <= d;
  always_ff @(posedge clk_a) live_q <= d;
  always_ff @(posedge clk_b) begin
    m_b <= mode_q;
    c_b <= cfg_q;
    l_b <= live_q;
  end
endmodule
