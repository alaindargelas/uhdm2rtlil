// An override actual Surelog leaves unfolded (`.ResetValue(ResetValues[k])`,
// OpenTitan prim_count under caliptra-ss otp_ctrl) is written in the
// INSTANTIATING scope: ResetValues' own `ResetValue` is the counter's, not
// the flop's.  Read in the flop's scope it named the flop's own ResetValue
// (Surelog reports that self-reference as EL0542), and the Width=1 counter's
// secondary flop reset to 0 instead of 1 (#2603).
package p;
  function automatic integer vbits(integer value);
    return (value == 1) ? 1 : $clog2(value);
  endfunction
  typedef struct packed { logic [7:0] size; } info_t;
  localparam info_t [1:0] PartInfo = '{'{size: 8'd16}, '{size: 8'd1}};
endpackage

module gflop #(parameter int Width = 1, parameter logic [Width-1:0] ResetValue = 0) (
  input clk_i, input rst_ni, input [Width-1:0] d_i,
  output logic [Width-1:0] q_o, output logic [Width-1:0] rv_o);
  always_ff @(posedge clk_i or negedge rst_ni)
    if (!rst_ni) q_o <= ResetValue;
    else         q_o <= d_i;
  assign rv_o = ResetValue;
endmodule

module pflop #(parameter int Width = 1, parameter logic [Width-1:0] ResetValue = 0) (
  input clk_i, input rst_ni, input [Width-1:0] d_i,
  output logic [Width-1:0] q_o, output logic [Width-1:0] rv_o);
  if (1) begin : gen_generic
    gflop #(.Width(Width), .ResetValue(ResetValue)) u_impl (.*);
  end
endmodule

module cnt #(parameter int Width = 2, parameter logic [Width-1:0] ResetValue = '0) (
  input clk_i, input rst_ni, input [1:0][Width-1:0] d_i,
  output logic [1:0][Width-1:0] q_o, output logic [1:0][Width-1:0] rv_o);
  localparam int NumCnt = 2;
  localparam logic [NumCnt-1:0][Width-1:0] ResetValues = {{Width{1'b1}} - ResetValue, ResetValue};
  for (genvar k = 0; k < NumCnt; k++) begin : gen_cnts
    pflop #(.Width(Width), .ResetValue(ResetValues[k])) u_cnt_flop (
      .clk_i, .rst_ni, .d_i(d_i[k]), .q_o(q_o[k]), .rv_o(rv_o[k]));
  end
endmodule

module part_buf import p::*; #(parameter info_t Info = '{size: 8'd4}) (
  input clk_i, input rst_ni, input [1:0] d_i, output logic [1:0] q_o, output logic [1:0] rv_o);
  localparam int N = int'(Info.size);
  localparam int CntWidth = vbits(N);
  logic [1:0][CntWidth-1:0] q, rv, d;
  for (genvar k = 0; k < 2; k++) begin : gen_d
    assign d[k] = CntWidth'(d_i[k]);
  end
  cnt #(.Width(CntWidth)) u_prim_count (.clk_i, .rst_ni, .d_i(d), .q_o(q), .rv_o(rv));
  assign q_o = {^q[1], ^q[0]};
  assign rv_o = {rv[1][0], rv[0][0]};
endmodule

module dut import p::*; (input clk_i, input rst_ni, input [3:0] d_i,
                         output logic [3:0] q_o, output logic [3:0] rv_o);
  for (genvar k = 0; k < 2; k++) begin : gen_partitions
    if (1) begin : gen_buffered
      part_buf #(.Info(PartInfo[k])) u_part_buf (
        .clk_i, .rst_ni, .d_i(d_i[2*k+:2]), .q_o(q_o[2*k+:2]), .rv_o(rv_o[2*k+:2]));
    end
  end
endmodule
