// Findings of `inputdriven`, after proc and before flatten.

// A latch proc_dlatch makes of a block that writes an input port (NVDLA,
// uhdm2rtlil #2591): its Q drives `din`.
module latch_on_input(input en, input [3:0] v, input [3:0] din, output [3:0] q);
  always @* if (en) din = v;
  assign q = din;
endmodule

// An instance output tied to an input of the parent, through a wire.
module sub(output o);
  assign o = 1'b1;
endmodule
module inst_on_input(input a, output y);
  wire w;
  assign w = a;
  sub u(.o(w));
  assign y = w;
endmodule

// Not findings: an inout driven by the module, a tri-state buffer on an
// inout, an input only read, and an output driven by logic.
module clean(input en, input [1:0] a, inout io, inout tio, output [1:0] o);
  assign io = en;
  assign tio = en ? a[0] : 1'bz;
  assign o = a + 2'd1;
endmodule

module top(input en, input [3:0] v, input [3:0] din, input a, input [1:0] b,
           inout io, inout tio, output [3:0] q, output y, output [1:0] o);
  latch_on_input l(.en(en), .v(v), .din(din), .q(q));
  inst_on_input i(.a(a), .y(y));
  clean c(.en(en), .a(b), .io(io), .tio(tio), .o(o));
endmodule
