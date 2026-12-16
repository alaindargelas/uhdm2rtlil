module edgedet_gen1 #(parameter int W = 4)
  (input  logic clk,
   input  logic rst,
   input  logic [2*(W)-1:0] x,
   output logic [2*(W)-1:0] p);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    edgedet #(.W(W), .RISE((((i) % 2) == 1))) u (.clk(clk),
      .rst(rst),
      .x(x[i*(W) +: (W)]),
      .p(p[i*(W) +: (W)]));
  end
endmodule
