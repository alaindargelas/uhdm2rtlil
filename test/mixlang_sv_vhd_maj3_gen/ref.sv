// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_maj3 #(parameter int W = 4)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] c,
   output logic [W-1:0] y);
  always_comb for (int k = 0; k < W; k++) y[k] = (int'(a[k]) + int'(b[k]) + int'(c[k])) >= 2;
endmodule

module mixlang_sv_vhd_maj3_gen_ref
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [5:0] c,
   output logic [5:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_maj3 #(.W(3)) u (.a(a[i*(3) +: (3)]),
      .b(b[i*(3) +: (3)]),
      .c(c[i*(3) +: (3)]),
      .y(y[i*(3) +: (3)]));
  end
endmodule
