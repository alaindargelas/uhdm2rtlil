// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_mskeq #(parameter int W = 6)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   input  logic [W-1:0] m,
   output logic eq,
   output logic [W-1:0] diff);
  always_comb begin
    eq = 1;
    for (int k = 0; k < W; k++) begin
      diff[k] = m[k] && (a[k] != b[k]);
      if (diff[k]) eq = 0;
    end
  end
endmodule

module r_mskeq_gen2 #(parameter int W = 6)
  (input  logic [2*(W)-1:0] a,
   input  logic [2*(W)-1:0] b,
   input  logic [2*(W)-1:0] m,
   output logic [1:0] eq,
   output logic [2*(W)-1:0] diff);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_mskeq #(.W(W)) u (.a(a[i*(W) +: (W)]),
      .b(b[i*(W) +: (W)]),
      .m(m[i*(W) +: (W)]),
      .eq(eq[i]),
      .diff(diff[i*(W) +: (W)]));
  end
endmodule

module r_mskeq_dir1 #(parameter int W = 6)
  (input  logic [2*(W)-1:0] a,
   input  logic [2*(W)-1:0] b,
   input  logic [2*(W)-1:0] m,
   output logic [1:0] eq,
   output logic [2*(W)-1:0] diff);
  r_mskeq_gen2 #(.W(W)) u0 (.a(a),
    .b(b),
    .m(m),
    .eq(eq),
    .diff(diff));
endmodule

module mixlang_vhd_sv_vhd_sv_mskeq_reg_dir_gen_ref
  (input  logic clk,
   input  logic rst,
   input  logic [5:0] a,
   input  logic [5:0] b,
   input  logic [5:0] m,
   output logic [1:0] eq,
   output logic [5:0] diff);
  logic [1:0] c_eq;
  logic [5:0] c_diff;
  r_mskeq_dir1 #(.W(3)) u0 (.a(a),
    .b(b),
    .m(m),
    .eq(c_eq),
    .diff(c_diff));
  always_ff @(posedge clk)
    if (rst) begin
      eq <= '0;
      diff <= '0;
    end else begin
      eq <= c_eq;
      diff <= c_diff;
    end
endmodule
