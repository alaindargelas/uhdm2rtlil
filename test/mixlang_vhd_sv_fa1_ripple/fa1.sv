module fa1
  (input  logic a,
   input  logic b,
   input  logic ci,
   output logic s,
   output logic co);
  assign s  = a ^ b ^ ci;
  assign co = (a & b) | (ci & (a ^ b));
endmodule
