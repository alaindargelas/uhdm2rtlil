module mixlang_sv_vhd_sv_shreg_gen_dir
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] en,
   input  logic [3:0] d,
   output logic [3:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    shreg_dir1 #(.W(2), .DEPTH(i+2)) u (.clk(clk),
      .rst(rst),
      .en(en[i]),
      .d(d[i*(2) +: (2)]),
      .q(q[i*(2) +: (2)]));
  end
endmodule
