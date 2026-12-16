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

module r_cmpmax_dir2 #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  r_cmpmax #(.W(W), .SGN(!SGN)) u0 (.a(a),
    .b(b),
    .gt(gt),
    .mx(mx));
endmodule

module r_cmpmax_dir1 #(parameter int W = 8,
    parameter bit SGN = 1'b0)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic gt,
   output logic [W-1:0] mx);
  r_cmpmax_dir2 #(.W(W), .SGN(SGN)) u0 (.a(a),
    .b(b),
    .gt(gt),
    .mx(mx));
endmodule

module mixlang_vhd_sv_vhd_sv_cmpmax_gen_dir_dir_ref
  (input  logic [7:0] a,
   input  logic [7:0] b,
   output logic [1:0] gt,
   output logic [7:0] mx);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_cmpmax_dir1 #(.W(4), .SGN((((i) % 2) == 1))) u (.a(a[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]),
      .gt(gt[i]),
      .mx(mx[i*(4) +: (4)]));
  end
endmodule
