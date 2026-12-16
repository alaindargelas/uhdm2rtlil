module mixlang_sv_vhd_muxn_pair
  (input  logic [15:0] d_0,
   input  logic [1:0] s_0,
   output logic [3:0] y_0,
   input  logic [23:0] d_1,
   input  logic [2:0] s_1,
   output logic [2:0] y_1);
  muxn #(.W(4), .B(2)) u0 (.d(d_0),
    .s(s_0),
    .y(y_0));
  muxn #(.W(3), .B(3)) u1 (.d(d_1),
    .s(s_1),
    .y(y_1));
endmodule
