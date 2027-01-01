// A module with ports and nothing else is the design's top when it is the
// only module of the compilation unit and nothing instantiates it (the
// dffx of test/escape_id).  read_uhdm boxed it, so `hierarchy -top dffx;
// rename -top gold` found "No top module found!" (#2574).  read_slang
// keeps it an ordinary, empty module; read_verilog boxes it.  Its outputs
// are undriven, as the source leaves them.
module dffx (
q,
qn ,
d,
clk,
rst
);

input d, clk, rst ;
output q, qn ;

endmodule
