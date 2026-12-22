// Two instances of the VHDL entity `lanes` from an SV generate block, each
// with its own BASE: lane i of instance k is x * (2 * i + 3) + 100 * k + i.
module mixed_sv_gen_vhdl_gensub_lanes (
  input  logic [7:0]  x,
  output logic [79:0] y
);
  for (genvar k = 0; k < 2; k++) begin : g
    lanes #(.BASE(100 * k)) u (.x(x), .y(y[40 * k +: 40]));
  end
endmodule
