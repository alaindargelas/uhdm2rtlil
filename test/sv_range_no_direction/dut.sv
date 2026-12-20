// SystemVerilog ranges have no direction and are never null: [0:3] and
// [-1:0] keep |msb - lsb| + 1 bits next to the VHDL null-range handling
// (#2307).
module dut(input logic [3:0] a, output logic [0:3] y, output logic [-1:0] z,
           output logic [7:0] c);
  logic [0:3] u;
  assign u = a;
  assign y = u;
  assign z = a[1:0];
  assign c = {u, a};
endmodule
