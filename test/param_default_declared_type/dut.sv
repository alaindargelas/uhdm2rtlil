// A parameter's default is converted to the parameter's declared type
// (LRM 6.20.2), as an assignment converts it: a narrower value is extended
// by its own signedness, an unsized fill fills the width, a 2-state type
// reads x as 0.  `parameter [3:0] P` (a range, no type keyword) is unsigned.
// The DEFINITION `pdt` is checked (read_uhdm imports it apart from the
// elaborated $paramod).  Its references were read wrong: with Surelog
// binding them to the parameter, `parameter [3:0] VX = 1'bx` read 4'x and
// `parameter [3:0] V8 = 4'b1000` sign-extended to 8'b11111000 (#2495);
// unbound, `parameter signed [3:0] PSS = 1'sb1` read 4'b0001 and the
// bit / byte parameters kept their x.
module pdt #(
  parameter        [3:0] VX  = 1'bx,
  parameter        [3:0] V8  = 4'b1000,
  parameter signed [3:0] PS  = 1'b1,
  parameter signed [3:0] PSS = 1'sb1,
  parameter bit    [3:0] PB  = 1'bx,
  parameter byte         PY  = 1'bx,
  parameter        [3:0] PF  = 'x,
  parameter              SZ  = 40,
  parameter              NEG = -3
) (output logic [3:0] o_vx, o_ps, o_pss, o_pb, o_pf,
   output logic [7:0] o_v8, o_ps8, o_py,
   output logic [63:0] o_sz, o_neg);
  assign o_vx  = VX;
  assign o_v8  = V8;
  assign o_ps  = PS;
  assign o_pss = PSS;
  assign o_ps8 = PS;
  assign o_pb  = PB;
  assign o_py  = PY;
  assign o_pf  = PF;
  assign o_sz  = SZ;
  assign o_neg = NEG;
endmodule

module dut (output logic [3:0] a, b, c, output logic [7:0] d, e,
            output logic [63:0] f, g);
  // the elaborated instance: its 2-state outputs are left open
  pdt u (.o_vx(), .o_ps(a), .o_pss(b), .o_pb(), .o_pf(), .o_v8(d), .o_ps8(e),
         .o_py(), .o_sz(f), .o_neg(g));
  assign c = 4'b0;
endmodule
