module mixlang_sv_vhd_sv_cmpmax_dir_pair
  (input  logic [3:0] a_0,
   input  logic [3:0] b_0,
   output logic gt_0,
   output logic [3:0] mx_0,
   input  logic [5:0] a_1,
   input  logic [5:0] b_1,
   output logic gt_1,
   output logic [5:0] mx_1);
  cmpmax_pair1 #(.W(4), .SGN(1'b1)) u0 (.a_0(a_0),
    .b_0(b_0),
    .gt_0(gt_0),
    .mx_0(mx_0),
    .a_1(a_1),
    .b_1(b_1),
    .gt_1(gt_1),
    .mx_1(mx_1));
endmodule
