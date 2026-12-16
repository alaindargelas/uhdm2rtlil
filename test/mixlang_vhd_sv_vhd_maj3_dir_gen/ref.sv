// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_maj3 #(parameter int W = 4)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] c,
   output logic [W-1:0] y);
  always_comb for (int k = 0; k < W; k++) y[k] = (int'(a[k]) + int'(b[k]) + int'(c[k])) >= 2;
endmodule

module r_maj3_gen1 #(parameter int W = 4)
  (input  logic [3*(W)-1:0] a,
   input  logic [3*(W)-1:0] b,
   input  logic [3*(W)-1:0] c,
   output logic [3*(W)-1:0] y);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_maj3 #(.W(W)) u (.a(a[i*(W) +: (W)]),
      .b(b[i*(W) +: (W)]),
      .c(c[i*(W) +: (W)]),
      .y(y[i*(W) +: (W)]));
  end
endmodule

module mixlang_vhd_sv_vhd_maj3_dir_gen_ref
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [5:0] c,
   output logic [5:0] y);
  r_maj3_gen1 #(.W(2)) u0 (.a(a),
    .b(b),
    .c(c),
    .y(y));
endmodule
