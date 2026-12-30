// A reference read_uhdm cannot resolve (#2533) used to be read as a fresh,
// undriven 1-bit wire with only a warning: every reader got X.  Here the
// name is undeclared in a parameterised child: the definition view nothing
// instantiates is skipped, the paramod copy the top instantiates reads it
// into an output, so the read is refused by name.
module child #(parameter int W = 4) (input logic [W-1:0] a, output logic [W-1:0] y);
  assign y = a ^ undeclared_mask;
endmodule
module dut (input logic [7:0] a, output logic [7:0] y);
  child #(.W(8)) u (.a(a), .y(y));
endmodule
