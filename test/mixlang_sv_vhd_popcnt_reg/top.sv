module mixlang_sv_vhd_popcnt_reg
  (input  logic clk,
   input  logic rst,
   input  logic [11:0] a,
   output logic [3:0] c);
  logic [3:0] c_c;
  popcnt #(.W(12), .CW(4)) u0 (.a(a),
    .c(c_c));
  always_ff @(posedge clk)
    if (rst) begin
      c <= '0;
    end else begin
      c <= c_c;
    end
endmodule
