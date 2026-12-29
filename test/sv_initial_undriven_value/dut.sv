// An initial block that needs the interpreter (an init loop) drives the
// values of the signals no process writes, as read_verilog does (#2520):
// `c = 8'd200` left c undriven and the memory its loop filled read x.  A
// signal an always_comb drives keeps that driver, and a register a clocked
// process writes keeps its initial value as an init only.
module sv_initial_undriven_value (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [1:0] ra,
    output logic [7:0] k, k2, k4,
    output logic [3:0] m0, mr
);
  logic [7:0] c, c2, c4;
  logic [3:0] mem [4];
  initial begin
    c = 8'd200;
    c2 = c + 8'd1;
    c4 = 8'd11;
    for (int i = 0; i < 4; i++) mem[i] = i + 1;
  end
  always_ff @(posedge clk) mem[0] <= a[3:0];
  always_comb c4 = ~a;
  assign k = c;
  assign k2 = c2;
  assign k4 = c4;
  assign m0 = mem[2];
  assign mr = mem[ra];
endmodule
