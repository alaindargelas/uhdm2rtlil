// A variable's declaration initializer in an INSTANTIATED module (#2473):
// only the elaborated instance carries it -- the definition the module is
// imported from has a plain net -- so the flop lost its \init and a variable
// nothing assigns read undriven.  The flop keeps `init 1`, `un` holds 9, and
// `mx`, which always_comb writes, follows d.
module sv_instance_var_init_c (input logic clk, input logic d, output logic q,
    output logic [3:0] u, output logic [3:0] m);
  logic ff = 1'b1;
  logic [3:0] un = 4'd9;
  logic [3:0] mx = 4'd6;
  always_ff @(posedge clk) ff <= d;
  always_comb mx = {d, d, d, d};
  assign q = ff;
  assign u = un;
  assign m = mx;
endmodule
module sv_instance_var_init (input logic clk, input logic d, output logic q,
    output logic [3:0] u, output logic [3:0] m);
  sv_instance_var_init_c dut (.clk(clk), .d(d), .q(q), .u(u), .m(m));
endmodule
