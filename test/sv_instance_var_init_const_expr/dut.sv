// In an INSTANTIATED module a variable's declaration initialiser is its
// register's initial value whatever constant expression gives it: a cast,
// a $unsigned / $signed, a parameter.  read_uhdm took only a literal on
// this path (#2473), so `logic ff = 1'($unsigned(1'b1));` lost its \init
// (#2565).  The same through a parameterised child, whose
// `4'($signed(2'b10))` built a $pos and lost its \init as well.  A literal
// and a variable nothing writes for contrast.
module c #(parameter logic [3:0] P = 4'h9) (input logic clk, input logic d, input logic [3:0] e,
          output logic q, output logic [3:0] r, output logic [3:0] s, output logic t, output logic [3:0] u);
  logic ff = 1'($unsigned(1'b1));
  logic [3:0] fr = 4'($signed(2'b10));
  logic [3:0] fp = P + 4'd1;
  logic fl = 1'b1;
  logic [3:0] ro = 4'(P);
  always_ff @(posedge clk) begin
    ff <= d;
    fr <= e;
    fp <= ~e;
    fl <= ~d;
  end
  assign q = ff;
  assign r = fr;
  assign s = fp;
  assign t = fl;
  assign u = ro;
endmodule
module n (input logic clk, input logic d, input logic [3:0] e,
          output logic q, output logic [3:0] r, output logic t);
  logic ff = 1'($unsigned(1'b1));
  logic [3:0] fr = 4'($signed(2'b10));
  logic fl = 1'b1;
  always_ff @(posedge clk) begin
    ff <= d;
    fr <= e;
    fl <= ~d;
  end
  assign q = ff;
  assign r = fr;
  assign t = fl;
endmodule
module dut (input logic clk, input logic d, input logic [3:0] e,
            output logic q, output logic [3:0] r, output logic [3:0] s, output logic t, output logic [3:0] u,
            output logic nq, output logic [3:0] nr, output logic nt);
  c #(.P(4'h5)) i (.clk(clk), .d(d), .e(e), .q(q), .r(r), .s(s), .t(t), .u(u));
  n j (.clk(clk), .d(d), .e(e), .q(nq), .r(nr), .t(nt));
endmodule
