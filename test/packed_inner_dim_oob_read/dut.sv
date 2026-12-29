// An index outside an INNER dimension of a packed multi-dimensional vector
// names no element and reads X (IEEE 1800-2017 7.4.6), even when the flat
// offset it adds up to stays inside the vector (chipsalliance/uhdm2rtlil#2512).
// `t[0][j][3]` at j = 3 read bit 15, the bit of t[1][0][3].
module dut(input logic [1:0][2:0][3:0] t, input logic [1:0] i, input logic [1:0] j,
           input logic [2:0] k, input logic [0:2][3:0] a, input logic [3:1][3:0] b,
           input logic [2:0][3:0] p, input int si, input logic [2:0][3:0] u [2],
           output logic y1, output logic [3:0] y2, output logic y3, output logic y4,
           output logic y5, output logic y6, output logic [3:0] y7, output logic [1:0] y8,
           output logic [1:0] y9, output logic y10, output logic y11, output logic y12,
           output logic y13, output logic y14, output logic [3:0] y15, output logic y16);
  assign y1 = t[i][j][3];          // the issue: j beyond [2:0]
  assign y2 = t[i][j];             // a whole element
  assign y3 = t[0][1][k];          // dynamic bit index beyond [3:0]
  assign y4 = t[0][j][1];          // constant outer, dynamic middle
  assign y5 = t[i][2][1];          // dynamic outer only
  assign y6 = a[j][2];             // ascending dimension
  assign y7 = b[j];                // dimension [3:1]: j = 0 is out
  assign y8 = t[i][j][2:1];        // trailing part-select
  assign y9 = t[i][j][1 +: 2];     // trailing indexed part-select
  assign y10 = t[1][0][3];         // constant, in range
  assign y11 = t[0][si][0];        // signed index, negative is out
  assign y12 = u[i[0]][j][3];      // unpacked array of packed 2-D elements
  assign y13 = p[j][3];            // 2-D packed
  always_comb y14 = t[i][j][0];    // procedural read
  assign y15 = t[j[0]][j];         // the same signal in two indices
  assign y16 = p[1][k];             // 2-D packed, dynamic bit index
endmodule
