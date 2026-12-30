// A package variable written (always_ff) and another read (initialized),
// by one module through an import (Surelog #4996: both are the
// package's objects).  Each is that module's own signal.
package p2;
  int b = 4;
  logic [3:0] c;
endpackage
module pkg_var_module_rw(input logic clk, input logic [3:0] d, output int o, output logic [3:0] q);
  import p2::*;
  always_ff @(posedge clk) c <= d;
  assign o = b;
  assign q = c;
endmodule
