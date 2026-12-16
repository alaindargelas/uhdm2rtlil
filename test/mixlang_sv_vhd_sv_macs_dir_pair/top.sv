module mixlang_sv_vhd_sv_macs_dir_pair
  (input  logic [2:0] a_0,
   input  logic [2:0] b_0,
   input  logic [5:0] c_0,
   output logic [5:0] y_0,
   input  logic [3:0] a_1,
   input  logic [3:0] b_1,
   input  logic [7:0] c_1,
   output logic [7:0] y_1);
  macs_pair1 #(.W(3)) u0 (.a_0(a_0),
    .b_0(b_0),
    .c_0(c_0),
    .y_0(y_0),
    .a_1(a_1),
    .b_1(b_1),
    .c_1(c_1),
    .y_1(y_1));
endmodule
