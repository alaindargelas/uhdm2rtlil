// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_satadd #(parameter int W = 8)
  (input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic [W-1:0] s,
   output logic ovf);
  always_comb begin
    longint unsigned sum;
    sum = longint'(a) + longint'(b);
    ovf = sum >= (64'd1 << W);
    s = ovf ? ~W'(0) : W'(sum);
  end
endmodule

module r_satadd_reg1 #(parameter int W = 8)
  (input  logic clk,
   input  logic rst_n,
   input  logic [W-1:0] a,
   input  logic [W-1:0] b,
   output logic [W-1:0] s,
   output logic ovf);
  logic [W-1:0] c_s;
  logic c_ovf;
  r_satadd #(.W(W)) u0 (.a(a),
    .b(b),
    .s(c_s),
    .ovf(c_ovf));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      s <= '0;
      ovf <= '0;
    end else begin
      s <= c_s;
      ovf <= c_ovf;
    end
endmodule

module mixlang_sv_vhd_sv_satadd_gen_reg_ref
  (input  logic clk,
   input  logic rst_n,
   input  logic [7:0] a,
   input  logic [7:0] b,
   output logic [7:0] s,
   output logic [1:0] ovf);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    r_satadd_reg1 #(.W(4)) u (.clk(clk),
      .rst_n(rst_n),
      .a(a[i*(4) +: (4)]),
      .b(b[i*(4) +: (4)]),
      .s(s[i*(4) +: (4)]),
      .ovf(ovf[i]));
  end
endmodule
