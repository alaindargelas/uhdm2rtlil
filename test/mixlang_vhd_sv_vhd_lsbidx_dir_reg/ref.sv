// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_lsbidx #(parameter int W = 8,
    parameter int B = 3)
  (input  logic [W-1:0] r,
   output logic [B-1:0] idx,
   output logic vld);
  always_comb begin
    logic found;
    found = 0;
    idx = '0;
    for (int k = 0; k < W; k++)
      if (!found && r[k]) begin idx = B'(k); found = 1; end
    vld = |r;
  end
endmodule

module r_lsbidx_reg1 #(parameter int W = 8,
    parameter int B = 3)
  (input  logic clk,
   input  logic rst,
   input  logic [W-1:0] r,
   output logic [B-1:0] idx,
   output logic vld);
  logic [B-1:0] c_idx;
  logic c_vld;
  r_lsbidx #(.W(W), .B(B)) u0 (.r(r),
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

module mixlang_vhd_sv_vhd_lsbidx_dir_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [7:0] r,
   output logic [2:0] idx,
   output logic vld);
  r_lsbidx_reg1 #(.W(8), .B(3)) u0 (.clk(clk),
    .rst(rst),
    .r(r),
    .idx(idx),
    .vld(vld));
endmodule
