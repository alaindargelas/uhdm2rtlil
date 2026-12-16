// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_muxn #(parameter int W = 4,
    parameter int B = 2)
  (input  logic [W*2**B-1:0] d,
   input  logic [B-1:0] s,
   output logic [W-1:0] y);
  always_comb begin
    y = 'x;
    for (int k = 0; k < 2**B; k++) if (s == k) y = d[k*W +: W];
  end
endmodule

module r_muxn_dir1 #(parameter int W = 4,
    parameter int B = 2)
  (input  logic [W*2**B-1:0] d,
   input  logic [B-1:0] s,
   output logic [W-1:0] y);
  r_muxn #(.W(W), .B(B)) u0 (.d(d),
    .s(s),
    .y(y));
endmodule

module mixlang_vhd_sv_vhd_muxn_reg_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [11:0] d,
   input  logic [1:0] s,
   output logic [2:0] y);
  logic [2:0] c_y;
  r_muxn_dir1 #(.W(3), .B(2)) u0 (.d(d),
    .s(s),
    .y(c_y));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule
