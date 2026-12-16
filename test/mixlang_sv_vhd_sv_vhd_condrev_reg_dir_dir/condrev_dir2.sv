module condrev_dir2 #(parameter int W = 6)
  (input  logic [W-1:0] d,
   input  logic en,
   output logic [W-1:0] q);
  condrev #(.W(W)) u0 (.d(d),
    .en(en),
    .q(q));
endmodule
