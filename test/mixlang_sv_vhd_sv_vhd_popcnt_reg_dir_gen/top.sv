module mixlang_sv_vhd_sv_vhd_popcnt_reg_dir_gen
  (input  logic clk,
   input  logic rst_n,
   input  logic [9:0] a,
   output logic [5:0] c);
  logic [5:0] c_c;
  popcnt_dir1 #(.W(5), .CW(3)) u0 (.a(a),
    .c(c_c));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      c <= '0;
    end else begin
      c <= c_c;
    end
endmodule
