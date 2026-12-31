// A part-select of a function formal declared ASCENDING (`input logic
// [0:15] x`) indexes the formal's own range: x[0:3] is its four MOST
// significant bits (LRM 7.4.6).  Inlined, read_uhdm took the select's
// bounds as bit offsets, and a folded call took them from the wrong end
// (#2551, the SystemVerilog side of the VHDL issue).  A folded call
// f(16'h00ff) is left out: read_verilog folds it to 0, and this test is
// also checked against read_verilog.
module dut(input logic [15:0] i, output logic [15:0] y1, y2, y3);
  function automatic logic [15:0] f(input logic [0:15] x);
    f = {x[0:3], x[4:15]};
  endfunction
  function automatic logic [15:0] g(input logic [8:23] x);
    g = {x[8:9], x[10:23]};
  endfunction
  function automatic logic [15:0] h(input logic [19:4] x);
    h = {x[19:16], x[15:4]};
  endfunction
  assign y1 = f(i);
  assign y2 = g(i);
  assign y3 = h(16'h1234) ^ f(i);
endmodule
