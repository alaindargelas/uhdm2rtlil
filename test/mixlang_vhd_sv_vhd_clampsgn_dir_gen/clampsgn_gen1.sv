module clampsgn_gen1 #(parameter int W = 8,
    parameter int LIM = 20)
  (input  logic signed [2*(W)-1:0] x,
   output logic signed [2*(W)-1:0] y,
   output logic [1:0] hit);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    clampsgn #(.W(W), .LIM(LIM+i)) u (.x(x[i*(W) +: (W)]),
      .y(y[i*(W) +: (W)]),
      .hit(hit[i]));
  end
endmodule
