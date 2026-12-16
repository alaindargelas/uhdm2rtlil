module mixlang_sv_vhd_fa1_ripple
  (input  logic [4:0] a,
   input  logic [4:0] b,
   input  logic ci,
   output logic [4:0] s,
   output logic co);
  logic [5:0] c;
  assign c[0] = ci;
  for (genvar i = 0; i < 5; i++) begin : gen_u
    fa1 u (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end
  assign co = c[5];
endmodule
