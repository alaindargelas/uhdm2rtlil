// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_satadd #(parameter int W = 8)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic [W-1:0] s,
   output logic ovf);
  always_comb begin
    longint unsigned sum;
    sum = longint'(a) + longint'(b);
    ovf = sum >= (64'd1 << W);
    s = ovf ? ~W'(0) : W'(sum);
  end
endmodule

module mixlang_vhd_sv_satadd_gen_ref
  (input  logic [11:0] a,
   input  logic [11:0] b,
   output logic [11:0] s,
   output logic [2:0] ovf);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_satadd #(.W(4)) u (.a(a[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]),
      .s(s[i*(4) +: (4)]),
      .ovf(ovf[i]));
  end
endmodule
