module sub #(parameter W=2) (input logic [W-1:0] a, output logic [W-1:0] y);
  assign y = ~a;
endmodule
module dut(input logic [3:0] a, output logic [3:0] y, output logic [1:0] z);
  sub #(.W(4)) u4 (.a(a), .y(y));
  sub u2 (.a(a[1:0]), .y(z));
endmodule
