// `'{default: V}` on a plain vector: every element is ONE bit, so each bit
// is V cast to one bit, its LSB (LRM 10.9.1).  `'{default: a[1:0]}` is
// {4{a[0]}}, not a[1:0] replicated (#2546).  A packed 2-D target keeps its
// element width (wt_dcache_mem's `'{default: rd_idx_i[sel]}`).
module dut(input logic [3:0] a, input logic [7:0] w, input logic s,
           output logic [3:0] o, output logic [31:0] m, output logic [5:0] v);
  logic [3:0][7:0] m2;
  assign o = '{default: a[2:1]};
  always_comb begin
    m2 = '{default: s ? w : ~w};
    v = '{default: {s, a[3]}};
  end
  assign m = m2;
endmodule
