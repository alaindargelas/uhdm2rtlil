// Three port-only modules; `-top s2` makes s2 the top (Surelog then lists
// only it as a top): it is not a black box.  Without -top the three would
// be three lone stubs, all black boxes (stubs.sv).
module s1(input a, output y);
endmodule
module s2(input [3:0] d, output q);
endmodule
module s3(input a, output y);
endmodule
