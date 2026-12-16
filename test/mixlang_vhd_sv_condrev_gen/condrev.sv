module condrev #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  assign q = en ? {<<{d}} : d;
endmodule
