module dec1h #(parameter int B = 3)
  (input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  assign y = en ? ((2**B)'(1) << sel) : '0;
endmodule
