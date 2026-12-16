module mixlang_sv_vhd_sv_vhd_satnarrow_reg_gen_dir
  (input  logic clk,
   input  logic rst,
   input  logic [13:0] x,
   output logic [9:0] y,
   output logic [1:0] sat);
  logic signed [9:0] c_y;
  logic [1:0] c_sat;
  satnarrow_gen1 #(.WI(7), .WO(5)) u0 (.x(x),
    .y(c_y),
    .sat(c_sat));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
      sat <= '0;
    end else begin
      y <= c_y;
      sat <= c_sat;
    end
endmodule
