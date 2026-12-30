// A package variable written in one module and read in another (Surelog
// #4996).  It is ONE variable (LRM 26.3): `rd` reads what `wr` drives.
// read_uhdm does not build such a variable across the hierarchy, so the read
// is refused by name, not read as an undriven wire (x).
package pkg;
  logic [7:0] shared;
endpackage

import pkg::*;

module wr (input logic [7:0] d);
  assign shared = d;
endmodule

module rd (output logic [7:0] q, output logic [7:0] q2);
  assign q = shared;
  assign q2 = pkg::shared;
endmodule

module pkg_var_cross_module (input logic [7:0] d, output logic [7:0] q,
                             output logic [7:0] q2);
  wr u_wr (.d(d));
  rd u_rd (.q(q), .q2(q2));
endmodule
