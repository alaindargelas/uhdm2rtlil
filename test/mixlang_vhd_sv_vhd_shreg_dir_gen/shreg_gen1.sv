module shreg_gen1 #(parameter int W = 4,
    parameter int DEPTH = 3)
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] en,
   input  logic [2*(W)-1:0] d,
   output logic [2*(W)-1:0] q);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    shreg #(.W(W), .DEPTH(DEPTH+i)) u (.clk(clk),
      .rst(rst),
      .en(en[i]),
      .d(d[i*(W) +: (W)]),
      .q(q[i*(W) +: (W)]));
  end
endmodule
