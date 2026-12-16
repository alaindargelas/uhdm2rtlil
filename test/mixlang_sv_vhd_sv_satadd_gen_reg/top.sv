module mixlang_sv_vhd_sv_satadd_gen_reg
  (input  logic clk,
   input  logic rst_n,
   input  logic [7:0] a,
   input  logic [7:0] b,
   output logic [7:0] s,
   output logic [1:0] ovf);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    satadd_reg1 #(.W(4)) u (.clk(clk),
      .rst_n(rst_n),
      .a(a[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]),
      .s(s[i*(4) +: (4)]),
      .ovf(ovf[i]));
  end
endmodule
