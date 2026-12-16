module mixlang_sv_vhd_mskeq_reg
  (input  logic clk,
   input  logic rst_n,
   input  logic [4:0] a,
   input  logic [4:0] b,
   input  logic [4:0] m,
   output logic eq,
   output logic [4:0] diff);
  logic c_eq;
  logic [4:0] c_diff;
  mskeq #(.W(5)) u0 (.a(a),
    .b(b),
    .m(m),
    .eq(c_eq),
    .diff(c_diff));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      eq <= '0;
      diff <= '0;
    end else begin
      eq <= c_eq;
      diff <= c_diff;
    end
endmodule
