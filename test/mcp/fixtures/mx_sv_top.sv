// mcp_serve test fixture, mixed: a SystemVerilog top over the VHDL vh_cnt
// (cnt.vhd).
module mx_sv_top (
  input  logic       clk, rst_n, en, spare,
  input  logic [3:0] d,
  output logic [3:0] q, cnt,
  output logic       ovf, par
);
  vh_cnt #(.W(4)) u_vh (.clk(clk), .rst_n(rst_n), .en(en), .d(d), .spare(spare),
                        .q(q), .cnt(cnt), .ovf(ovf));
  assign par = ^cnt;
endmodule
