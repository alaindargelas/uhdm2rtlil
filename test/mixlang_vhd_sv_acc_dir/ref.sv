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

module mixlang_vhd_sv_acc_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic en,
   input  logic signed [4:0] d,
   output logic signed [6:0] q);
  r_acc #(.W(5)) u0 (.clk(clk),
    .rst_n(rst_n),
    .en(en),
    .d(d),
    .q(q));
endmodule
