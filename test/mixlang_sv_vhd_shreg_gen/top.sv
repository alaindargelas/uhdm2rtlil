module mixlang_sv_vhd_shreg_gen
  (input  logic clk,
   input  logic rst,
   input  logic [2:0] en,
   input  logic [5:0] d,
   output logic [5:0] q);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    shreg #(.W(2), .DEPTH(i+2)) u (.clk(clk),
      .rst(rst),
      .en(en[i]),
      .d(d[i*(2) +: (2)]),
      .q(q[i*(2) +: (2)]));
  end
endmodule
