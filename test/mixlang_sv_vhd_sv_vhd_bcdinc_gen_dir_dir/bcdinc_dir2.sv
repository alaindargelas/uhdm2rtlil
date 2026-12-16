module bcdinc_dir2 #(parameter int ND = 2)
  (input  logic [4*ND-1:0] d,
   input  logic ci,
   output logic [4*ND-1:0] q,
   output logic co);
  bcdinc #(.ND(ND)) u0 (.d(d),
    .ci(ci),
    .q(q),
    .co(co));
endmodule
