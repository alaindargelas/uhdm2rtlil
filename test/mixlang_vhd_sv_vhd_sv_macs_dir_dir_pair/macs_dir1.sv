module macs_dir1 #(parameter int W = 4)
  (input  logic signed [W-1:0] a_0,
   input  logic signed [W-1:0] b_0,
   input  logic signed [2*W-1:0] c_0,
   output logic signed [2*W-1:0] y_0,
   input  logic signed [(W+1)-1:0] a_1,
   input  logic signed [(W+1)-1:0] b_1,
   input  logic signed [2*(W+1)-1:0] c_1,
   output logic signed [2*(W+1)-1:0] y_1);
  macs_pair2 #(.W(W)) u0 (.a_0(a_0),
    .b_0(b_0),
    .c_0(c_0),
    .y_0(y_0),
    .a_1(a_1),
    .b_1(b_1),
    .c_1(c_1),
    .y_1(y_1));
endmodule
