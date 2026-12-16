module mixlang_sv_vhd_lsbidx_reg
  (input  logic clk,
   input  logic rst_n,
   input  logic [5:0] r,
   output logic [2:0] idx,
   output logic vld);
  logic [2:0] c_idx;
  logic c_vld;
  lsbidx #(.W(6), .B(3)) u0 (.r(r),
    .idx(c_idx),
    .vld(c_vld));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      idx <= '0;
      vld <= '0;
    end else begin
      idx <= c_idx;
      vld <= c_vld;
    end
endmodule
