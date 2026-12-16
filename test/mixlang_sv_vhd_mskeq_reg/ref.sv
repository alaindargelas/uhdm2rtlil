// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_mskeq #(parameter int W = 6)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] m,
   output logic eq,
   output logic [W-1:0] diff);
  always_comb begin
    eq = 1;
    for (int k = 0; k < W; k++) begin
      diff[k] = m[k] && (a[k] != b[k]);
      if (diff[k]) eq = 0;
    end
  end
endmodule

module mixlang_sv_vhd_mskeq_reg_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [4:0] a,
   input  logic [4:0] b,
   input  logic [4:0] m,
   output logic eq,
   output logic [4:0] diff);
  logic c_eq;
  logic [4:0] c_diff;
  r_mskeq #(.W(5)) u0 (.a(a),
    .b(b),
    .m(m),
    .eq(c_eq),
    .diff(c_diff));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      eq <= '0;
      diff <= '0;
    end else begin
      eq <= c_eq;
      diff <= c_diff;
    end
endmodule
