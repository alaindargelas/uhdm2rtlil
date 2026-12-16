// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_dec1h #(parameter int B = 3)
  (input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  always_comb
    for (int k = 0; k < 2**B; k++) y[k] = en && (sel == k);
endmodule

module mixlang_vhd_sv_dec1h_gen_ref
  (input  logic [3:0] sel,
   input  logic [1:0] en,
   output logic [7:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_dec1h #(.B(2)) u (.sel(sel[i*(2) +: (2)]),
      .en(en[i]),
      .y(y[i*(4) +: (4)]));
  end
endmodule
