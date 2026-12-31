// An unpacked array VARIABLE initialised with '{default: V}: every ELEMENT
// starts at V, and an element a process writes is a register with that
// initial value.  read_uhdm replicated V bitwise (5 made every bit 1) and
// CONNECTED the array to it, so the always_ff write was lost: d0 = dout =
// -1 (#2559).  Also an array declared without a typedef, a logic-vector
// element, an array nothing writes, and positional and keyed initialisers.
module dut(input logic clk, input int din, input logic [7:0] bin,
           output int dout, output int d0, output logic [7:0] b0, output logic [7:0] b1,
           output int r0, output int r1, output logic [3:0] p0, p1, p2, output logic [3:0] k0, k1, k2);
  typedef int chain_t [0:1];
  chain_t chain = '{default: 5};
  logic [7:0] bv [2] = '{default: 8'h3c};
  int ro [1:0] = '{default: -3};
  logic [3:0] pv [0:2] = '{4'h1, 4'h2, 4'h3};
  logic [3:0] kv [2:0] = '{1: 4'h9, default: 4'h6};
  always_ff @(posedge clk) begin
    chain[1] <= din;
    bv[0] <= bin;
    pv[2] <= bin[3:0];
    kv[1] <= bin[7:4];
  end
  assign dout = chain[1];
  assign d0 = chain[0];
  assign b0 = bv[0];
  assign b1 = bv[1];
  assign r0 = ro[0];
  assign r1 = ro[1];
  assign p0 = pv[0];
  assign p1 = pv[1];
  assign p2 = pv[2];
  assign k0 = kv[0];
  assign k1 = kv[1];
  assign k2 = kv[2];
endmodule
