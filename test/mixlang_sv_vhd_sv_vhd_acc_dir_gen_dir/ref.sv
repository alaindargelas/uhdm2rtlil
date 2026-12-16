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

module r_acc_dir2 #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   input  logic signed [(W+1)-1:0] d,
   output logic signed [(W+1)+2-1:0] q);
  r_acc #(.W(W+1)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .d(d),
    .q(q));
endmodule

module r_acc_gen1 #(parameter int W = 6)
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] en,
   input  logic signed [2*((W+1))-1:0] d,
   output logic signed [2*((W+1)+2)-1:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_acc_dir2 #(.W(W)) u (.clk(clk),
      .rst_n(rst_n),
      .en(en[i]),
      .d(d[i*((W+1)) +: ((W+1))]),
      .q(q[i*((W+1)+2) +: ((W+1)+2)]));
  end
endmodule

module mixlang_sv_vhd_sv_vhd_acc_dir_gen_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] en,
   input  logic [9:0] d,
   output logic [13:0] q);
  r_acc_gen1 #(.W(4)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .d(d),
    .q(q));
endmodule
