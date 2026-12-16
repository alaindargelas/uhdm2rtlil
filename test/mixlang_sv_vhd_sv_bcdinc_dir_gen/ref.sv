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

module r_bcdinc_gen1 #(parameter int ND = 2)
  (input  logic [2*(4*ND)-1:0] d,
   input  logic [1:0] ci,
   output logic [2*(4*ND)-1:0] q,
   output logic [1:0] co);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_bcdinc #(.ND(ND)) u (.d(d[i*(4*ND) +: (4*ND)]),
      .ci(ci[i]),
      .q(q[i*(4*ND) +: (4*ND)]),
      .co(co[i]));
  end
endmodule

module mixlang_sv_vhd_sv_bcdinc_dir_gen_ref
  (input  logic [15:0] d,
   input  logic [1:0] ci,
   output logic [15:0] q,
   output logic [1:0] co);
  r_bcdinc_gen1 #(.ND(2)) u0 (.d(d),
    .ci(ci),
    .q(q),
    .co(co));
endmodule
