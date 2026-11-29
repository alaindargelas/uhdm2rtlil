// An empty module with ports is taken for a black-box STUB only when
// something instantiates it.  The UNinstantiated empty module here (only a
// `specify` block, like ivtest pr1695257) is the design's top: marked
// blackbox, `hierarchy -auto-top` found no top at all ("Design has no top
// module").  The instantiated empty `stub` stays a black box.
module stub(input a, output y);
endmodule

module empty_top(input CL, input [3:0] D, output [3:0] Q);
  specify
    (CL *> Q) = (1.0, 1.0);
  endspecify
endmodule

module user(input a, output y);
  stub u(.a(a), .y(y));
endmodule
