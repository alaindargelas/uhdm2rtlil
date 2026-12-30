// A block-local variable's declaration initializer in an initial block the
// interpreter runs (`logic [3:0] k = 4'd2;`) is its first value: Surelog
// hands it over as an assignment whose LHS is the variable itself, which
// the interpreter dropped, so k read 0 and ys was 1, not 3 (#2538).  The
// static, automatic and implicitly static forms all start at their
// initializer; a later initializer reads an earlier one.  A real local the
// block never reads (`r`) is a write the interpreter cannot hold: only a
// warning, since nothing reads it (its read is test/RealValue's refusal).
module sv_initial_block_local_init (
    output logic [3:0] ys, ya, yi,
    output logic [7:0] yc
);
  initial begin
    static logic [3:0] k = 4'd2;
    real r = 0.25;
    ys = k + 4'd1;
  end
  initial begin
    automatic logic [3:0] k = 4'd5;
    ya = k + 4'd1;
  end
  initial begin : named
    logic [3:0] k = 4'd9;
    bit [7:0] m = 8'd40;
    bit [7:0] n = m + 8'd2;
    yi = k - 4'd1;
    yc = n;
  end
endmodule
