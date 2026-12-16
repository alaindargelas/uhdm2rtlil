// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_condrev #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  always_comb for (int k = 0; k < W; k++) q[k] = en ? d[W-1-k] : d[k];
endmodule

module r_condrev_dir2 #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  r_condrev #(.W(W)) u0 (.d(d),
    .en(en),
    .q(q));
endmodule

module r_condrev_dir1 #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  r_condrev_dir2 #(.W(W)) u0 (.d(d),
    .en(en),
    .q(q));
endmodule

module mixlang_sv_vhd_sv_vhd_condrev_reg_dir_dir_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [3:0] d,
   input  logic en,
   output logic [3:0] q);
  logic [3:0] c_q;
  r_condrev_dir1 #(.W(4)) u0 (.d(d),
    .en(en),
    .q(c_q));
  always_ff @(posedge clk)
    if (!rst_n) begin
      q <= '0;
    end else begin
      q <= c_q;
    end
endmodule
