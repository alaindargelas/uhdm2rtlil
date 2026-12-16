// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_gray2bin #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  always_comb for (int k = 0; k < W; k++) b[k] = ^(g >> k);
endmodule

module r_gray2bin_dir1 #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  r_gray2bin #(.W(W)) u0 (.g(g),
    .b(b));
endmodule

module mixlang_vhd_sv_vhd_gray2bin_gen_dir_ref
  (input  logic [9:0] g,
   output logic [9:0] b);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_gray2bin_dir1 #(.W(5)) u (.g(g[i*(5) +: (5)]),
      .b(b[i*(5) +: (5)]));
  end
endmodule
