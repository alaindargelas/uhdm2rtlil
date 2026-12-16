// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_gray2bin #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  always_comb for (int k = 0; k < W; k++) b[k] = ^(g >> k);
endmodule

module mixlang_sv_vhd_gray2bin_gen_ref
  (input  logic [11:0] g,
   output logic [11:0] b);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_gray2bin #(.W(4)) u (.g(g[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]));
  end
endmodule
