// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_acc #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   input  logic signed [W-1:0] d,
   output logic signed [W+2-1:0] q);
  always @(posedge clk or negedge rst_n)
    if (rst_n == 1'b0) q <= 0;
    else if (en == 1'b1) q <= q + {{2{d[W-1]}}, d};
endmodule

module r_acc_pair1 #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   input  logic signed [W-1:0] d_0,
   output logic signed [W+2-1:0] q_0,
   input  logic en_1,
   input  logic signed [(W-1)-1:0] d_1,
   output logic signed [(W-1)+2-1:0] q_1);
  r_acc #(.W(W)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en_0),
    .d(d_0),
    .q(q_0));
  r_acc #(.W(W-1)) u1 (.clk(clk),
    .rst_n(rst_n),
    .en(en_1),
    .d(d_1),
    .q(q_1));
endmodule

module mixlang_vhd_sv_vhd_acc_dir_pair_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic en_0,
   input  logic [4:0] d_0,
   output logic [6:0] q_0,
   input  logic en_1,
   input  logic [3:0] d_1,
   output logic [5:0] q_1);
  r_acc_pair1 #(.W(5)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en_0(en_0),
    .d_0(d_0),
    .q_0(q_0),
    .en_1(en_1),
    .d_1(d_1),
    .q_1(q_1));
endmodule
