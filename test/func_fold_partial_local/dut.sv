// #2529: a function called with constant arguments is folded at compile
// time.  A 4-state local the body writes only in part keeps X in the bits it
// never writes, and an indexed part-select (`+:` / `-:`) is a write and a
// read of the bits its declared range names.
package p;
  function automatic logic [15:0] part(logic [15:0] x);
    logic [15:0] r;
    r[0 +: 8] = x[0 +: 8];
    return r;
  endfunction
  // Every bit written: by `-:` and `+:` into a local declared [23:8], from a
  // formal declared ascending [0:15].
  function automatic logic [15:0] full(logic [0:15] x);
    logic [23:8] r;
    r[23 -: 4] = x[0 +: 4];
    r[8 +: 12] = x[4 +: 12];
    return r;
  endfunction
  function automatic logic [7:0] two_state(logic [7:0] x);
    bit [7:0] r;
    r[7 -: 4] = x[3 -: 4];
    return r;
  endfunction
endpackage
module dut(input logic [15:0] i, output logic [7:0] lo, output logic [15:0] o1,
           output logic [15:0] o2, output logic [7:0] o3, output logic [15:0] oi);
  logic [15:0] c1;
  assign c1 = p::part(16'hABCD);
  assign lo = c1[7:0];
  assign o1 = c1;
  assign o2 = p::full(16'h1234) ^ i;
  assign o3 = p::two_state(8'h5A) ^ i[7:0];
  assign oi = p::part(i);
endmodule
