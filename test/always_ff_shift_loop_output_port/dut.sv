// An `X[i] <= X[i-1]` shift register in an always_ff for-loop on
// (1) an unpacked OUTPUT port: import_port already made the element wires
//     `\u[0..3]`, and the shift-register pre-scan's addWire of `\u[0]` aborted
//     read_uhdm with `count_id(id) == 0` (#2507);
// (2) a `reg [7:0] M [1:4]`: the pre-scan made 15-bit `\M[0..3]` (the sizes
//     of mul_unsigned's `M`), so `q = M[4]` read X.
module dut (input logic clk, input logic [3:0] b, output logic [3:0] u [0:3],
            input logic [7:0] vb, output logic [7:0] q);
  always_ff @(posedge clk) begin
    u[0] <= b;
    for (int i = 1; i <= 3; i++) u[i] <= u[i-1];
  end

  reg [7:0] M [1:4];
  integer i;
  always @(posedge clk) begin
    M[1] <= vb;
    for (i = 1; i < 4; i = i + 1) M[i+1] <= M[i];
  end
  assign q = M[4];
endmodule
