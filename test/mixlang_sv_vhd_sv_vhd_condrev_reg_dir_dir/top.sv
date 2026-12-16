module mixlang_sv_vhd_sv_vhd_condrev_reg_dir_dir
  (input  logic clk,
   input  logic rst_n,
   input  logic [3:0] d,
   input  logic en,
   output logic [3:0] q);
  logic [3:0] c_q;
  condrev_dir1 #(.W(4)) u0 (.d(d),
    .en(en),
    .q(c_q));
  always_ff @(posedge clk)
    if (!rst_n) begin
      q <= '0;
    end else begin
      q <= c_q;
    end
endmodule
