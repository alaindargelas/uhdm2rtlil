// mcp_serve test fixture, SystemVerilog: a counter with known checkrtl
// findings -- `hole` is read and never assigned (undriven), `spare` is never
// read (unused), `md` has two drivers (multidriven) -- a small RAM and an
// asynchronous reset.  cnt.vhd is the same design in VHDL.
module sv_cnt #(parameter int W = 4) (
  input  logic         clk, rst_n, en,
  input  logic [W-1:0] d,
  input  logic         spare,
  output logic [W-1:0] q,
  output logic [W-1:0] cnt,
  output logic         ovf
);
  logic [W-1:0] hole;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= '0;
    else if (en) cnt <= cnt + 1'b1;
  always_ff @(posedge clk) q <= d ^ hole;
  assign ovf = &cnt;
endmodule

module sv_top (
  input  logic       clk, rst_n, en, we, spare,
  input  logic [3:0] d, wa, ra,
  input  logic [7:0] wd,
  output logic [3:0] q, cnt,
  output logic [7:0] rd,
  output logic       ovf, mdo
);
  logic [7:0] mem [0:15];
  wire md;
  assign md = d[0];
  assign md = d[1];
  assign mdo = md;
  always_ff @(posedge clk) if (we) mem[wa] <= wd;
  assign rd = mem[ra];
  sv_cnt #(.W(4)) u_cnt (.clk(clk), .rst_n(rst_n), .en(en), .d(d), .spare(spare),
                         .q(q), .cnt(cnt), .ovf(ovf));
endmodule
