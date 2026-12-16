module mskeq_dir1 #(parameter int W = 6)
  (input  logic [2*(W)-1:0] a,
   input  logic [2*(W)-1:0] b,
   input  logic [2*(W)-1:0] m,
   output logic [1:0] eq,
   output logic [2*(W)-1:0] diff);
  mskeq_gen2 #(.W(W)) u0 (.a(a),
    .b(b),
    .m(m),
    .eq(eq),
    .diff(diff));
endmodule
