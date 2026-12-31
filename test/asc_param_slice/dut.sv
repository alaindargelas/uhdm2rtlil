// A part-select of a PARAMETER selects in its declared range: u[5:7] of
// `localparam logic [4:7] u = 4'b1011` is 3'b011, u[5] is 0, ud[6:5] of
// `logic [7:4] ud = 4'b1001` is 2'b00.  read_uhdm took the select's bounds
// of a parameter as bit offsets, so u[5:7] fell off the 4-bit value and read
// 3'x (#2554).
package asc_param_slice_pkg;
  localparam logic [4:7] PU = 4'b1101;
endpackage
module dut(input logic [2:0] a, output logic [1:0] y1, y2, y5, output logic [2:0] y3, y6,
           output logic y4, output logic [3:0] y7);
  localparam logic [4:7] u = 4'b1011;
  localparam logic [7:4] ud = 4'b1001;
  localparam logic [0:7] z = 8'b1100_1010;
  assign y1 = u[4:5];
  assign y2 = ud[6:5];
  assign y3 = u[5:7] ^ a;
  assign y4 = u[5];
  assign y5 = asc_param_slice_pkg::PU[6:7];
  assign y6 = z[1:3] ^ a;
  assign y7 = z[4:7];
endmodule
