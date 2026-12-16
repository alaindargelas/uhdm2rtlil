// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_satnarrow #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  always_comb begin
    int v;
    v = int'(x);
    sat = v >= (1 << (WO-1)) || v < -(1 << (WO-1));
    if (v >= (1 << (WO-1))) v = (1 << (WO-1)) - 1;
    if (v < -(1 << (WO-1))) v = -(1 << (WO-1));
    y = WO'(v);
  end
endmodule

module r_satnarrow_dir2 #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [WI-1:0] x,
   output logic signed [WO-1:0] y,
   output logic sat);
  r_satnarrow #(.WI(WI), .WO(WO)) u0 (.x(x),
    .y(y),
    .sat(sat));
endmodule

module r_satnarrow_gen1 #(parameter int WI = 8,
    parameter int WO = 5)
  (input  logic signed [2*(WI)-1:0] x,
   output logic signed [2*(WO)-1:0] y,
   output logic [1:0] sat);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_satnarrow_dir2 #(.WI(WI), .WO(WO)) u (.x(x[i*(WI) +: (WI)]),
      .y(y[i*(WO) +: (WO)]),
      .sat(sat[i]));
  end
endmodule

module mixlang_sv_vhd_sv_vhd_satnarrow_reg_gen_dir_ref
  (input  logic clk,
   input  logic rst,
   input  logic [13:0] x,
   output logic [9:0] y,
   output logic [1:0] sat);
  logic signed [9:0] c_y;
  logic [1:0] c_sat;
  r_satnarrow_gen1 #(.WI(7), .WO(5)) u0 (.x(x),
    .y(c_y),
    .sat(c_sat));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
      sat <= '0;
    end else begin
      y <= c_y;
      sat <= c_sat;
    end
endmodule
