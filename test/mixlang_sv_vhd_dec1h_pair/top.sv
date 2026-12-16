module mixlang_sv_vhd_dec1h_pair
  (input  logic [1:0] sel_0,
   input  logic en_0,
   output logic [3:0] y_0,
   input  logic [2:0] sel_1,
   input  logic en_1,
   output logic [7:0] y_1);
  dec1h #(.B(2)) u0 (.sel(sel_0),
    .en(en_0),
    .y(y_0));
  dec1h #(.B(3)) u1 (.sel(sel_1),
    .en(en_1),
    .y(y_1));
endmodule
