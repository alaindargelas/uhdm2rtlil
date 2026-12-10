// Blocking slice writes in an unrolled for loop of a clocked block, read
// later in the same clock.  `s[x*4 +: 4]` looked like a DYNAMIC indexed
// part-select (its base is not a constant until the loop is unrolled), and
// a loop inside a conditional was sent to the same old sync path; that path
// threads no blocking value through the unrolled writes, so the read saw
// the registered value, a clock late.
module dut (
    input  logic        clk,
    input  logic        en,
    input  logic [3:0]  ben,
    input  logic [15:0] d,
    output logic [15:0] q_top,
    output logic [15:0] q_cond
);
  logic [15:0] s, r;
  always @(posedge clk) begin
    for (int x = 0; x < 4; x++)
      if (ben[x]) s[x*4 +: 4] = d[x*4 +: 4];
    q_top <= s;
  end
  always @(posedge clk) begin
    if (en)
      for (int x = 0; x < 4; x++)
        if (ben[x]) r[x*4 +: 4] = d[x*4 +: 4];
    q_cond <= r;
  end
endmodule
