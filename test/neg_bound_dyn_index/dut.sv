// A dynamic select of a vector declared with a NEGATIVE bound indexes the
// declared range: c[k] of `logic [-1:1] c` with k = -1 is c[-1], the MSB.
// read_uhdm took a -1 bound for "no declared range" and shifted c by the
// raw index (an unsigned 2-bit k = -1 read as 3, out of range): 0 or X
// where the constant select c[-1] read 1 (#2556).  Also a descending
// [1:-2] vector, a packed array of [-2:1] elements and an in-range
// unsigned index.
module dut(input logic signed [1:0] k, input logic [1:0] u, input logic [-1:1] c,
           input logic [1:-2] d, input logic [-2:1][3:0] p,
           output logic y, y2, y3, yd, yu, output logic [3:0] yp);
  assign y  = c[int'(k)];
  assign y2 = c[-1];
  assign y3 = c[k];
  assign yd = d[k];
  assign yu = c[2'(u) - 1];
  assign yp = p[k];
endmodule
