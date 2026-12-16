// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_modcnt #(parameter int W = 4,
    parameter int M = 10)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   output logic [W-1:0] q,
   output logic wrap);
  int cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= 0;
    else if (en) cnt <= (cnt + 1) % M;
  assign q = W'(cnt);
  assign wrap = en & (cnt == M - 1);
endmodule

module mixlang_sv_vhd_modcnt_gen_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [2:0] en,
   output logic [11:0] q,
   output logic [2:0] wrap);
  for (genvar i = 0; i < 3; i++) begin : gen_u
    r_modcnt #(.W(4), .M(10+2*i)) u (.clk(clk),
      .rst_n(rst_n),
      .en(en[i]),
      .q(q[i*(4) +: (4)]),
      .wrap(wrap[i]));
  end
endmodule
