// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_dec1h #(parameter int B = 3)
  (input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  always_comb
    for (int k = 0; k < 2**B; k++) y[k] = en && (sel == k);
endmodule

module r_dec1h_gen1 #(parameter int B = 3)
  (input  logic [2*(B)-1:0] sel,
   input  logic [1:0] en,
   output logic [2*(2**B)-1:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_dec1h #(.B(B)) u (.sel(sel[i*(B) +: (B)]),
      .en(en[i]),
      .y(y[i*(2**B) +: (2**B)]));
  end
endmodule

module mixlang_sv_vhd_sv_dec1h_dir_gen_ref
  (input  logic [3:0] sel,
   input  logic [1:0] en,
   output logic [7:0] y);
  r_dec1h_gen1 #(.B(2)) u0 (.sel(sel),
    .en(en),
    .y(y));
endmodule
