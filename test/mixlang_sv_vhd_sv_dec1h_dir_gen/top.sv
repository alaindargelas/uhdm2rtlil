module mixlang_sv_vhd_sv_dec1h_dir_gen
  (input  logic [3:0] sel,
   input  logic [1:0] en,
   output logic [7:0] y);
  dec1h_gen1 #(.B(2)) u0 (.sel(sel),
    .en(en),
    .y(y));
endmodule
