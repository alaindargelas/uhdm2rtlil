module mixlang_sv_vhd_xorfold_reg
  (input  logic clk,
   input  logic rst,
   input  logic [11:0] a,
   output logic [2:0] y);
  logic [2:0] c_y;
  xorfold #(.W(3), .K(4)) u0 (.a(a),
    .y(c_y));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule
