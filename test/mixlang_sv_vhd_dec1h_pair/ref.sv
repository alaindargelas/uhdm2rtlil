// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_dec1h #(parameter int B = 3)
  (input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  always_comb
    for (int k = 0; k < 2**B; k++) y[k] = en && (sel == k);
endmodule

module mixlang_sv_vhd_dec1h_pair_ref
  (input  logic [1:0] sel_0,
   input  logic en_0,
   output logic [3:0] y_0,
   input  logic [2:0] sel_1,
   input  logic en_1,
   output logic [7:0] y_1);
  r_dec1h #(.B(2)) u0 (.sel(sel_0),
    .en(en_0),
    .y(y_0));
  r_dec1h #(.B(3)) u1 (.sel(sel_1),
    .en(en_1),
    .y(y_1));
endmodule
