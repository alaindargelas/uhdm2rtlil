// A BLOCKING write to a dynamically indexed element of a packed array in an
// always_ff, then a read of it in the same activation (#2477): the read must
// see the value just written.  The write was not recorded as the in-flight
// value unless an earlier whole write had made one, so q took the old
// element.  An ascending array and a constant-index read are checked too.
module packed_array_blocking_write_read_ff (input logic clk, input logic [1:0] a,
    input logic [7:0] d, input logic we, output logic [7:0] q, output logic [7:0] qa,
    output logic [7:0] q0);
  logic [3:0][7:0] mem;
  logic [0:3][7:0] mema;
  always_ff @(posedge clk) begin
    if (we === 1'b1) mem[a] = d;
    q <= mem[a];
    q0 <= mem[0];
  end
  always_ff @(posedge clk) begin
    if (we) mema[a] = d;
    qa <= mema[a];
  end
endmodule
