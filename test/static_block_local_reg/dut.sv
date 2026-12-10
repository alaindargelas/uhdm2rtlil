// A STATIC variable declared inside a clocked block keeps its value from one
// clock to the next (the default lifetime in a module's always block, and
// every VHDL process variable).  read_uhdm made each of these a per-clock
// temp: the accumulator had no flop and the memory no storage.
module dut (
    input  logic       clk,
    input  logic [1:0] a,
    input  logic [7:0] d,
    input  logic       we,
    output logic [7:0] acc_o,
    output logic [7:0] q
);
  always @(posedge clk) begin
    logic [7:0] acc;              // a register
    acc = acc + d;
    acc_o <= acc;
  end
  always @(posedge clk) begin
    logic [7:0] mem [0:3];        // a memory, written before it is read
    if (we) mem[a] = d;
    q <= mem[a];
  end
endmodule
