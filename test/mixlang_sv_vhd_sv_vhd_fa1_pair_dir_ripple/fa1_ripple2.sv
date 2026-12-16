module fa1_ripple2 #(parameter int N = 4)
  (input  logic [N-1:0] a,
   input  logic [N-1:0] b,
   input  logic ci,
   output logic [N-1:0] s,
   output logic co);
  logic [N:0] c;
  assign c[0] = ci;
  for (genvar i = 0; i < N; i++) begin : gen_u
    fa1 u (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end
  assign co = c[N];
endmodule
