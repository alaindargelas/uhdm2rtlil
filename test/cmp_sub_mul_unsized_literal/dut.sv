// A relational operator sizes its operands to max(self-size(L), self-size(R))
// and an UNSIZED literal is 32 bits (LRM 5.7.1, 11.6.1), so in
// `ra >= fs - ll*8` (all 32-bit but ll) the product and the difference are
// 32 bits wide.  read_uhdm built `ll*8` (and `fs - 1`) at the 64 bits
// Surelog stores the literal at: the difference never wrapped at 32 bits,
// and the compare took the wrong branch (#2549).
module dut(input logic [31:0] ra, input logic [31:0] fs, input logic [7:0] ll,
           output logic y_ge, output logic y_lt, output logic y_swap, output logic y_eq,
           output logic y_lmul, output logic y_sub1, output logic y_add, output logic y_proc,
           output logic [31:0] d);
  assign y_ge   = ra >= fs - ll*8;       // the issue
  assign y_lt   = ra < fs - ll*8;
  assign y_swap = fs - ll*8 <= ra;
  assign y_eq   = ra == fs - ll*8 + 32'd0;
  assign y_lmul = ra >= fs - 8*ll;       // the literal on the left
  assign y_sub1 = ra >= fs - 1;          // a literal straight under the -
  assign y_add  = ra >= fs + ll*8;       // the sum wraps at 32 bits
  always_comb begin
    y_proc = 1'b0;
    if (ra >= fs - ll*8) y_proc = 1'b1;
  end
  assign d = fs - ll*8;
endmodule
