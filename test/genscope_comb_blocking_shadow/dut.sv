// A module-scope `reg cur` and a generate-scope `reg cur`, each written with
// blocking assignments in its own combinational block and read back in the
// same pass.  Each read must take ITS scope's in-flight value: the module's
// `cur` is written in the same process as the generate-scope read, so a
// lookup by the bare name would hand the generate-scope read the module's
// value (#2588).
module dut #(parameter N = 2) (
  input  [3:0] a,
  input  [3:0] b,
  output reg [3:0] m0, m1,
  output reg [3:0] g0, g1, g2
);
  reg [3:0] cur;
  always @* begin
    cur = a;
    m0 = cur;
    cur = cur + 4'd3;
    m1 = cur;
  end
generate
if (N == 1) begin : g1b
  always @* begin g0 = 0; g1 = 0; g2 = 0; end
end else begin : g
  reg [3:0] cur;
  always @* begin
    cur = b;
    g0 = cur;
    cur = cur ^ a;
    g1 = cur;
    cur = cur + 4'd1;
    g2 = cur;
  end
end
endgenerate
endmodule
