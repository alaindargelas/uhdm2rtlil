module satnarrow #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  localparam int HI = 2**(WO-1) - 1;
  localparam int LO = -(2**(WO-1));
  assign y   = (x > HI) ? WO'(HI) : (x < LO) ? WO'(LO) : WO'(x);
  assign sat = (x > HI) || (x < LO);
endmodule
