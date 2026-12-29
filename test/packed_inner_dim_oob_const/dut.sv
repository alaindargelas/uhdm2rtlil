// A CONSTANT index outside an inner packed dimension makes the whole select
// X (IEEE 1800-2017 7.4.6), whatever the other indices are: `t[i][3][3]` read
// t[i+1][0][3] (chipsalliance/uhdm2rtlil#2512).  slang rejects a constant
// out-of-range index, so this test has no slang miter.
module dut(input logic [1:0][2:0][3:0] t, input logic [1:0] i,
           output logic y1, output logic y2, output logic [3:0] y3, output logic y4);
  assign y1 = t[0][3][3];
  assign y2 = t[i][3][3];
  assign y3 = t[i][3];
  assign y4 = t[i][1][3];   // in range
endmodule
