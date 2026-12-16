// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_cmpmax #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  always_comb begin
    logic [W:0] ea, eb;
    ea = {1'b0, SGN ? {~a[W-1], a[W-2:0]} : a};
    eb = {1'b0, SGN ? {~b[W-1], b[W-2:0]} : b};
    gt = ea > eb;
    mx = gt ? a : b;
  end
endmodule

module mixlang_sv_vhd_cmpmax_gen_ref
  (input  logic [19:0] a,
   input  logic [19:0] b,
   output logic [3:0] gt,
   output logic [19:0] mx);
  for (genvar i = 0; i < 4; i++) begin : gen_u
    r_cmpmax #(.W(5), .SGN((((i) % 2) == 1))) u (.a(a[i*(5) +: (5)]),
      .b(b[i*(5) +: (5)]),
      .gt(gt[i]),
      .mx(mx[i*(5) +: (5)]));
  end
endmodule
