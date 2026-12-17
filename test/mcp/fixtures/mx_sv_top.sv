// mcp_serve test fixture, mixed: a SystemVerilog top over the VHDL vh_cnt
// (cnt.vhd), with a small RAM.
module mx_sv_top (
  input  logic       clk, rst_n, en, spare, we,
  input  logic [3:0] d, wa, ra,
  output logic [3:0] q, cnt, rd,
  output logic       ovf, par
);
  logic [3:0] mem [0:15];
  always_ff @(posedge clk) if (we) mem[wa] <= d;
  assign rd = mem[ra];
  vh_cnt #(.W(4)) u_vh (.clk(clk), .rst_n(rst_n), .en(en), .d(d), .spare(spare),
                        .q(q), .cnt(cnt), .ovf(ovf));
  assign par = ^cnt;
endmodule
