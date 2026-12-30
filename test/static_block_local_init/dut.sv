// A static variable of a block in always_ff is initialized ONCE, before any
// process starts (IEEE 1800-2017 6.21): `k` is a register that starts at 2
// (#2534).  Surelog hands the initializer over as an assignment statement
// whose LHS is the variable itself; it was dropped and `k` had no init.
// The automatic twin is test/automatic_block_local_init.
module dut(input logic clk, input logic [3:0] a, output logic [3:0] r);
  always_ff @(posedge clk) begin : b
    static logic [3:0] k = 4'd2;
    k = k + a;
    r <= k;
  end
endmodule
