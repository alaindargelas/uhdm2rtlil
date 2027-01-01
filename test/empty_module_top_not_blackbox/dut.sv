// The black-box shapes of #2574 are in dffx.sv, named_top.sv and
// stubs.sv, read only by test_structural.ys: an empty top's outputs are
// undriven, which the workflow's co-sim reports as vacuous.
module empty_module_top_not_blackbox(input a, output y);
  assign y = ~a;
endmodule
