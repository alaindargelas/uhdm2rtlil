module mixlang_sv_vhd_modcnt_gen
  (input  logic clk,
   input  logic rst_n,
   input  logic [2:0] en,
   output logic [11:0] q,
   output logic [2:0] wrap);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    modcnt #(.W(4), .M(10+2*i)) u (.clk(clk),
      .rst_n(rst_n),
      .en(en[i]),
      .q(q[i*(4) +: (4)]),
      .wrap(wrap[i]));
  end
endmodule
