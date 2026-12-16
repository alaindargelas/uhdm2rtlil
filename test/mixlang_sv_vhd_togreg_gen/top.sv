module mixlang_sv_vhd_togreg_gen
  (input  logic clk,
   input  logic rst,
   input  logic [5:0] t,
   output logic [5:0] q,
   output logic [1:0] par);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    togreg #(.W(3)) u (.clk(clk),
      .rst(rst),
      .t(t[i*(3) +: (3)]),
      .q(q[i*(3) +: (3)]),
      .par(par[i]));
  end
endmodule
