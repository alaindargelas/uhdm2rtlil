module mixlang_sv_vhd_runmax_gen
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] clr,
   input  logic [7:0] d,
   output logic [7:0] m);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    runmax #(.W(4), .SGN((((i) % 2) == 1))) u (.clk(clk),
      .rst(rst),
      .clr(clr[i]),
      .d(d[i*(4) +: (4)]),
      .m(m[i*(4) +: (4)]));
  end
endmodule
