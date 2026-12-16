// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_bcdinc #(parameter int ND = 2)
  (input  logic [4*ND-1:0] d,
   input  logic ci,
   output logic [4*ND-1:0] q,
   output logic co);
  always_comb begin
    int carry;
    carry = ci;
    for (int k = 0; k < ND; k++) begin
      int v;
      v = d[4*k +: 4] + carry;
      if (carry != 0 && v >= 10) begin q[4*k +: 4] = 0; carry = 1; end
      else begin q[4*k +: 4] = 4'(v); carry = 0; end
    end
    co = carry[0];
  end
endmodule

module mixlang_sv_vhd_bcdinc_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [7:0] d,
   input  logic ci,
   output logic [7:0] q,
   output logic co);
  logic [7:0] c_q;
  logic c_co;
  r_bcdinc #(.ND(2)) u0 (.d(d),
    .ci(ci),
    .q(c_q),
    .co(c_co));
  always_ff @(posedge clk)
    if (rst) begin
      q <= '0;
      co <= '0;
    end else begin
      q <= c_q;
      co <= c_co;
    end
endmodule
