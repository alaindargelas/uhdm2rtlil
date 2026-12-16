// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_popcnt #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [W-1:0] a,
   output logic [CW-1:0] c);
  assign c = CW'($countones(a));
endmodule

module r_popcnt_gen2 #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [2*(W)-1:0] a,
   output logic [2*(CW)-1:0] c);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_popcnt #(.W(W), .CW(CW)) u (.a(a[i*(W) +: (W)]),
      .c(c[i*(CW) +: (CW)]));
  end
endmodule

module r_popcnt_dir1 #(parameter int W = 8,
    parameter int CW = 4)
  (input  logic [2*(W)-1:0] a,
   output logic [2*(CW)-1:0] c);
  r_popcnt_gen2 #(.W(W), .CW(CW)) u0 (.a(a),
    .c(c));
endmodule

module mixlang_sv_vhd_sv_vhd_popcnt_reg_dir_gen_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [9:0] a,
   output logic [5:0] c);
  logic [5:0] c_c;
  r_popcnt_dir1 #(.W(5), .CW(3)) u0 (.a(a),
    .c(c_c));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      c <= '0;
    end else begin
      c <= c_c;
    end
endmodule
