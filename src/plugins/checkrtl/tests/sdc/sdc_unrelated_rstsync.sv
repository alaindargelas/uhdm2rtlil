// Issue #2260: a reset synchronized in clock ca and used by a flop of cb,
// two primary clocks the constraints never relate.
module sdc_unrelated_rstsync (input logic ca, input logic cb, input logic rst_in, input logic d, output logic q);
  logic [1:0] rs;                       // reset synchronizer, in ca
  always_ff @(posedge ca or posedge rst_in)
    if (rst_in) rs <= 2'b11;
    else        rs <= {rs[0], 1'b0};
  always_ff @(posedge cb or posedge rs[1])  // a flop of cb, reset by it
    if (rs[1]) q <= 1'b0;
    else       q <= q ^ d;
endmodule
