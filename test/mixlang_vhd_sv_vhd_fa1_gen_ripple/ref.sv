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

module r_fa1_ripple1 #(parameter int N = 4)
  (input  logic [N-1:0] a,
   input  logic [N-1:0] b,
   input  logic ci,
   output logic [N-1:0] s,
   output logic co);
  logic [N:0] c;
  assign c[0] = ci;
  for (genvar i = 0; i < N; i++) begin : gen_u
    r_fa1 u (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end
  assign co = c[N];
endmodule

module mixlang_vhd_sv_vhd_fa1_gen_ripple_ref
  (input  logic [7:0] a,
   input  logic [7:0] b,
   input  logic [1:0] ci,
   output logic [7:0] s,
   output logic [1:0] co);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_fa1_ripple1 #(.N(4)) u (.a(a[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]),
      .ci(ci[i]),
      .s(s[i*(4) +: (4)]),
      .co(co[i]));
  end
endmodule
