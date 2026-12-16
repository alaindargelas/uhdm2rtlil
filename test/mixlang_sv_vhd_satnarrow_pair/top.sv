module mixlang_sv_vhd_satnarrow_pair
  (input  logic [7:0] x_0,
   output logic [4:0] y_0,
   output logic sat_0,
   input  logic [5:0] x_1,
   output logic [3:0] y_1,
   output logic sat_1);
  satnarrow #(.WI(8), .WO(5)) u0 (.x(x_0),
    .y(y_0),
    .sat(sat_0));
  satnarrow #(.WI(6), .WO(4)) u1 (.x(x_1),
    .y(y_1),
    .sat(sat_1));
endmodule
