// A variable declared in a GENERATE scope, written with blocking assignments
// in a combinational block and read back in the same pass.  The wire is
// `g.cur`; the read asked for the bare `cur` and took the variable's FINAL
// value, so `cur = off; s0 = cur; cur = cur + 1;` gave s0 = off + 1.
// verilog-pcie's pcie_tlp_fifo (its segment packer, inside a generate-if)
// then selected one segment twice: 7 sweep rows diverged (#2588).
module dut #(parameter N = 2) (
  input [1:0] v,
  input [1:0] eop,
  input [1:0] off,
  output reg [1:0] s0, s1,
  output reg [2:0] cnt,
  output reg [1:0] a0, a1
);
generate
if (N == 1) begin : g1
  always @* begin s0 = 0; s1 = 0; cnt = 0; a0 = 0; a1 = 0; end
end else begin : g
  reg [1:0] cur, t;
  reg ov, sv;
  integer o, s;
  // Straight-line read after write.
  always @* begin
    t  = off;
    a0 = t;
    t  = t + 2'd1;
    a1 = t ^ v;
  end
  // The packer: a loop-carried index advanced inside a nested loop.
  always @* begin
    s0 = 0; s1 = 0; cnt = 0;
    cur = off; ov = 1'b1;
    for (o = 0; o < 2; o = o + 1) begin
      if (v[cur[0] +: 1] && ov) begin
        if (o == 0) s0 = cur; else s1 = cur;
        sv = 1'b1;
        for (s = 0; s < 1; s = s + 1) begin
          if (v[cur[0] +: 1] && sv) begin
            cnt = cnt + 3'd1;
            if (eop[cur[0] +: 1]) sv = 1'b0;
            cur = cur + 2'd1;
          end else sv = 1'b0;
        end
      end else ov = 1'b0;
    end
  end
end
endgenerate
endmodule
