// In an always_ff, a whole-vector nonblocking write followed by a write
// through a DYNAMIC bit-select of the same vector (`r <= a; r[i] <= 0;`):
// the bit write's read-modify-write started from the REGISTER instead of the
// pending value `a`, so the whole-vector write was lost (#2369).  The bit
// write arrives with the process, not a case, at the top of the block, and
// only a case's pending actions were searched.
module ff_whole_then_dyn_bit_write (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [2:0] i,
    output logic [7:0] r,
    output logic [0:7] q,
    output logic       ok_r,
    output logic       ok_q);
  logic [7:0] a_r;
  logic [2:0] i_r;
  always_ff @(posedge clk) begin
    a_r <= a;
    i_r <= i;
    r <= a;
    r[i] <= 1'b0;
    q <= a;
    q[i] <= 1'b1;
  end
  assign ok_r = (r == (a_r & ~(8'b1 << i_r)));
  assign ok_q = (q == (a_r | (8'b1000_0000 >> i_r)));
endmodule
