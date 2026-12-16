// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_popcnt #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [W-1:0] a,
   output logic [CW-1:0] c);
  assign c = CW'($countones(a));
endmodule

module mixlang_sv_vhd_popcnt_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [11:0] a,
   output logic [3:0] c);
  logic [3:0] c_c;
  r_popcnt #(.W(12), .CW(4)) u0 (.a(a),
    .c(c_c));
  always_ff @(posedge clk)
    if (rst) begin
      c <= '0;
    end else begin
      c <= c_c;
    end
endmodule
