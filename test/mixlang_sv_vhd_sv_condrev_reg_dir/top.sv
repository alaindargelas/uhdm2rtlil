module mixlang_sv_vhd_sv_condrev_reg_dir
  (input  logic clk,
   input  logic rst,
   input  logic [4:0] d,
   input  logic en,
   output logic [4:0] q);
  logic [4:0] c_q;
  condrev_dir1 #(.W(5)) u0 (.d(d),
    .en(en),
    .q(c_q));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      q <= '0;
    end else begin
      q <= c_q;
    end
endmodule
