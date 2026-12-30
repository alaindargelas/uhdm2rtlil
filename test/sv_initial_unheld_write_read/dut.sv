// A write in an interpreted initial block that the interpreter cannot hold
// (a part-select target, `x[3:0] = k`) leaves x without that value.  The
// design reads x through `assign y = x`, so the read is refused rather than
// x driven wrong (#2538).  Were x unread, it would only be a warning.
module sv_initial_unheld_write_read (output logic [7:0] y);
  logic [7:0] x;
  initial begin
    logic [3:0] k = 4'd5;
    x = 8'd0;
    x[3:0] = k;
  end
  assign y = x;
endmodule
