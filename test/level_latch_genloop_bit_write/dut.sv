// A generate loop of LEVEL-sensitive per-bit processes writing one element
// of an unpacked array (NVDLA's RAMDP_* models, #2591):
//
//     for (idx ...) always @(bitclk[idx] or clk or wa or din[idx])
//       if (bitclk[idx] && clk) array[wa][idx] <= din[idx];
//
// Every process staged its write through the FIRST process's `$0\array[k]`,
// which only that process commits: bits 1.. were never updated and the
// latches proc_dlatch built drove the written value, the INPUT port din.
// A flattened netlist hides it (the port merges into the parent's net), so
// the gate is structural: no cell may drive an input port.  lvl_two_slices
// is one process writing two slices of one element (the staging temp widens).
module lvl_ram #(parameter W = 4, B = 3, A = 2) (
  input  logic         clk,
  input  logic [A-1:0] wa,
  input  logic [B-1:0] din,
  input  logic [B-1:0] bwe,
  input  logic [A-1:0] ra,
  output logic [B-1:0] dout
);
  reg [B-1:0] array [0:W-1];
  wire [B-1:0] bitclk = {B{clk}} & bwe;
  genvar idx;
  generate
    for (idx = 0; idx < B; idx = idx + 1) begin : write
      always @(bitclk[idx] or clk or wa or din[idx])
        if (bitclk[idx] && clk) array[wa][idx] <= din[idx];
    end
  endgenerate
  assign dout = array[ra];
endmodule

module lvl_two_slices (
  input  logic       en,
  input  logic [1:0] a,
  input  logic       x,
  input  logic [1:0] y,
  input  logic [1:0] ra,
  output logic [2:0] q
);
  reg [2:0] m [0:3];
  always @(en or a or x or y)
    if (en) begin
      m[a][0]   <= x;
      m[a][2:1] <= y;
    end
  assign q = m[ra];
endmodule

module level_latch_genloop_bit_write (
  input  logic       clk,
  input  logic [1:0] wa,
  input  logic       d,
  input  logic [2:0] bwe,
  input  logic [1:0] ra,
  output logic [2:0] q,
  input  logic       en,
  input  logic       x,
  input  logic [1:0] y,
  output logic [2:0] q2
);
  // upper data bits tied off, as the folded NVDLA wrapper does
  lvl_ram #(.W(4), .B(3), .A(2)) u_ram (
    .clk(clk), .wa(wa), .din({2'b01, d}), .bwe(bwe), .ra(ra), .dout(q));
  lvl_two_slices u_two (.en(en), .a(wa), .x(x), .y(y), .ra(ra), .q(q2));
endmodule
