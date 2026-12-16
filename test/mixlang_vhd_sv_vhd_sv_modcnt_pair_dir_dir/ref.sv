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

module r_modcnt_dir2 #(parameter int W = 4,
    parameter int M = 10)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   output logic [W-1:0] q,
   output logic wrap);
  r_modcnt #(.W(W), .M(M)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .q(q),
    .wrap(wrap));
endmodule

module r_modcnt_dir1 #(parameter int W = 4,
    parameter int M = 10)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   output logic [W-1:0] q,
   output logic wrap);
  r_modcnt_dir2 #(.W(W), .M(M)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .q(q),
    .wrap(wrap));
endmodule

module mixlang_vhd_sv_vhd_sv_modcnt_pair_dir_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   output logic [3:0] q_0,
   output logic wrap_0,
   input  logic en_1,
   output logic [2:0] q_1,
   output logic wrap_1);
  r_modcnt_dir1 #(.W(4), .M(11)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en_0),
    .q(q_0),
    .wrap(wrap_0));
  r_modcnt_dir1 #(.W(3), .M(7)) u1 (.clk(clk),
    .rst_n(rst_n),
    .en(en_1),
    .q(q_1),
    .wrap(wrap_1));
endmodule
