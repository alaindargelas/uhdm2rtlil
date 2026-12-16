// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_macs #(parameter int W = 4)
  (input  logic signed [W-1:0] a,
   input  logic signed [W-1:0] b,
   input  logic signed [2*W-1:0] c,
   output logic signed [2*W-1:0] y);
  assign y = (2*W)'(int'(a) * int'(b) + int'(c));
endmodule

module mixlang_sv_vhd_macs_gen_ref
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [11:0] c,
   output logic [11:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_macs #(.W(3)) u (.a(a[i*(3) +: (3)]),
      .b(b[i*(3) +: (3)]),
      .c(c[i*(6) +: (6)]),
      .y(y[i*(6) +: (6)]));
  end
endmodule
