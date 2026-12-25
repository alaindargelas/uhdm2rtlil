// IEEE 1800-2023 28.9: an ARRAY of MOS switches passes values with a
// strength, which RTLIL cannot express.  It used to be dropped without a
// word (y undriven); the read is refused by name.
module dut(input logic [1:0] a, input logic en, output wire [1:0] y);
  nmos n[1:0] (y, a, en);
endmodule
