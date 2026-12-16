module mixlang_sv_vhd_bcdinc_reg
  (input  logic clk,
   input  logic rst,
   input  logic [7:0] d,
   input  logic ci,
   output logic [7:0] q,
   output logic co);
  logic [7:0] c_q;
  logic c_co;
  bcdinc #(.ND(2)) u0 (.d(d),
    .ci(ci),
    .q(c_q),
    .co(c_co));
  always_ff @(posedge clk)
    if (rst) begin
      q <= '0;
      co <= '0;
    end else begin
      q <= c_q;
      co <= c_co;
    end
endmodule
