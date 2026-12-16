module gray2bin_dir1 #(parameter int W = 6)
  (input  logic [W-1:0] g,
   output logic [W-1:0] b);
  gray2bin #(.W(W)) u0 (.g(g),
    .b(b));
endmodule
