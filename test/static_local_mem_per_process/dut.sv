// Two clocked blocks each declare their OWN static array `mem` (two VHDL
// processes each with `variable memory : ram_t`, GhdlSynth issue1780).  They
// are different variables, so they are two memories: read_uhdm merged them
// into one, and each block read the other's writes.
module dut (
    input  logic       clk,
    input  logic [1:0] a,
    input  logic [7:0] d,
    input  logic       we_a,
    input  logic       we_b,
    output logic [7:0] qa,
    output logic [7:0] qb
);
  always @(posedge clk) begin
    logic [7:0] mem [0:3];
    if (we_a) mem[a] = d;
    qa <= mem[a];
  end
  always @(posedge clk) begin
    logic [7:0] mem [0:3];
    if (we_b) mem[a] = ~d;
    qb <= mem[a];
  end
endmodule
