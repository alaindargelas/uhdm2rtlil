// A write through a DYNAMIC indexed part-select of an ASCENDING vector
// (`logic [0:7] z; z[i +: 2] = ...`) lands on the selected bits (#2368):
// it was shifted by the HDL offset as if the vector were descending, so
// the write came out mirrored.  Combinational (+: / -:, a non-zero-based
// [3:10], a 16-bit [0:15] with a scaled offset) and clocked (+: / -:).
module sv_ascending_dyn_partsel_write (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [2:0] i,
    input  logic [3:0] j,
    output logic       ok1, ok2, ok3, ok4, ok5, ok6
);
  logic [0:7]  z, m, q, p;
  logic [3:10] g;
  logic [0:15] h;
  logic [7:0]  a_r;
  logic [2:0]  i_r;
  always_comb begin
    z = a;
    z[i +: 2] = 2'b10;            // z[i] = 1, z[i+1] = 0
  end
  always_comb begin
    m = a;
    m[i -: 3] = 3'b011;           // m[i-2] = 0, m[i-1] = 1, m[i] = 1
  end
  always_comb begin
    g = a;
    g[j +: 2] = 2'b01;            // g[j] = 0, g[j+1] = 1
  end
  always_comb begin
    h = {a, a};
    h[{i, 1'b0} +: 2] = 2'b10;    // h[2i] = 1, h[2i+1] = 0
  end
  always_ff @(posedge clk) begin
    a_r <= a;
    i_r <= i;
    q[i +: 2] <= a[1:0];          // q[i] = a[1], q[i+1] = a[0]
    p[i -: 2] <= a[1:0];          // p[i-1] = a[1], p[i] = a[0]
  end
  assign ok1 = (i == 7) || (z[i] == 1'b1 && z[i+1] == 1'b0);
  assign ok2 = (i < 2) || (m[i-2] == 1'b0 && m[i-1] == 1'b1 && m[i] == 1'b1);
  assign ok3 = (j < 3 || j > 9) || (g[j] == 1'b0 && g[j+1] == 1'b1);
  assign ok4 = (h[2*i] == 1'b1 && h[2*i+1] == 1'b0);
  assign ok5 = (i_r == 7) || (q[i_r] == a_r[1] && q[i_r+1] == a_r[0]);
  assign ok6 = (i_r == 0) || (p[i_r-1] == a_r[1] && p[i_r] == a_r[0]);
endmodule
