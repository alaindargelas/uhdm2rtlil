// An AUTOMATIC block local is initialized at every entry into the block, so
// its declaration initializer stays an assignment: r takes 2 + a at each
// edge and `k` is no register.  The static twin is
// test/static_block_local_init (#2534).
module dut(input logic clk, input logic [3:0] a, output logic [3:0] r);
  always_ff @(posedge clk) begin : b
    automatic logic [3:0] k = 4'd2;
    k = k + a;
    r <= k;
  end
endmodule
