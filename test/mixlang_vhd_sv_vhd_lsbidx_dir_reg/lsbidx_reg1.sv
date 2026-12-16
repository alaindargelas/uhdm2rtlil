module lsbidx_reg1 #(parameter int W = 8,
    parameter int B = 3)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] r,
   output logic [B-1:0] idx,
   output logic vld);
  logic [B-1:0] c_idx;
  logic c_vld;
  lsbidx #(.W(W), .B(B)) u0 (.r(r),
    .idx(c_idx),
    .vld(c_vld));
  always_ff @(posedge clk)
    if (rst) begin
      idx <= '0;
      vld <= '0;
    end else begin
      idx <= c_idx;
      vld <= c_vld;
    end
endmodule
