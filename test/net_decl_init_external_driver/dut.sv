// Net-declaration initialisers in CHILD modules, next to drivers from
// OUTSIDE the child.  Surelog puts the initialisers on the module definition
// too (Surelog #4929); the reader's recovery from the elaborated instance
// skips a net the definition already initialises (by name), so each net
// keeps exactly one driver -- and the drivers that come from the parent
// (a port connection, a hierarchical assign) and a generate scope's net of
// the same name are kept.  `leaf` is imported from its DEFINITION (two
// instances, no parameters: the recovery runs); `leafg` has a generate
// scope's `t` too; `leafp` is imported from its elaborated $paramod
// instances (the recovery does not run).
module leaf (
  input  logic [1:0] a,
  input  logic [1:0] b,
  output logic [1:0] o_and,
  output logic [1:0] o_ext
);
  wire [1:0] t = a & b;             // initialised in the definition
  wire [1:0] ext;                   // driven only from the parent
  assign o_and = t;
  assign o_ext = ext;
endmodule

module leafg (
  input  logic [1:0] a,
  input  logic [1:0] b,
  output logic [1:0] o_and,
  output logic [1:0] o_gen
);
  wire [1:0] t = a & b;
  assign o_and = t;
  if (1) begin : g
    wire [1:0] t = a | b;           // a generate scope's `t`: another net
    assign o_gen = t;
  end
endmodule

module leafp #(parameter int N = 2) (
  input  logic [N-1:0] a,
  input  logic [N-1:0] b,
  output logic [N-1:0] o_xor
);
  wire [N-1:0] t = a ^ b;
  assign o_xor = t;
endmodule

module dut (
  input  logic [1:0] a,
  input  logic [1:0] b,
  input  logic       c,
  output logic [1:0] y_and, y_ext,
  output logic [1:0] z_and, z_ext,
  output logic [1:0] g_and, g_gen,
  output logic [1:0] p_xor2,
  output logic       p_xor1
);
  wire [1:0] x = a ^ b;             // the top's own initialiser feeds a port
  leaf u_y (.a(x), .b(b), .o_and(y_and), .o_ext(y_ext));
  leaf u_z (.a(a), .b({c, c}), .o_and(z_and), .o_ext(z_ext));
  assign u_y.ext = a & ~b;          // hierarchical assigns into the children
  assign u_z.ext = {c, ~c};
  leafg u_g (.a(x), .b(a), .o_and(g_and), .o_gen(g_gen));
  leafp #(.N(2)) u_p2 (.a(a), .b(x), .o_xor(p_xor2));
  leafp #(.N(1)) u_p1 (.a(c), .b(a[1]), .o_xor(p_xor1));
endmodule
