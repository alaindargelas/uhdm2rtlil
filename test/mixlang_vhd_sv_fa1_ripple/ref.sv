// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_fa1
  (input  logic a,
   input  logic b,
   input  logic ci,
   output logic s,
   output logic co);
  assign {co, s} = 2'(a) + 2'(b) + 2'(ci);
endmodule

module mixlang_vhd_sv_fa1_ripple_ref
  (input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic ci,
   output logic [5:0] s,
   output logic co);
  logic [6:0] c;
  assign c[0] = ci;
  for (genvar i = 0; i < 6; i++) begin : gen_u
    r_fa1 u (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end
  assign co = c[6];
endmodule
