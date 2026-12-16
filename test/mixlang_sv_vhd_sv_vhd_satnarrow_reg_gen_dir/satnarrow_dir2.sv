module satnarrow_dir2 #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  satnarrow #(.WI(WI), .WO(WO)) u0 (.x(x),
    .y(y),
    .sat(sat));
endmodule
