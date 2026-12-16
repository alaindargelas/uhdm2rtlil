module bshift #(parameter int SB = 3,
    parameter bit ROT = 1'b0)
  (input  logic [2**SB-1:0] d,
   input  logic [SB-1:0] amt,
   input  logic left,
   output logic [2**SB-1:0] q);
  localparam int W = 2**SB;
  logic [W-1:0] sl, sr;
  assign sl = d << amt;
  assign sr = d >> amt;
  assign q = ROT ? (left ? sl | (d >> (W - amt)) : sr | (d << (W - amt))) : (left ? sl : sr);
endmodule
