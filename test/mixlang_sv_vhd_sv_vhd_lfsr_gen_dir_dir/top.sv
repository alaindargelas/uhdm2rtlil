module mixlang_sv_vhd_sv_vhd_lfsr_gen_dir_dir
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] ld,
   input  logic [9:0] d,
   output logic [9:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    lfsr_dir1 #(.W(5), .TAPS(18), .SEED(i+1)) u (.clk(clk),
      .rst_n(rst_n),
      .ld(ld[i]),
      .d(d[i*(5) +: (5)]),
      .q(q[i*(5) +: (5)]));
  end
endmodule
