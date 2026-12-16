// Behavioural reference model (independent of the mixed-language RTL):
// the co-sim (# simref) and test_structural.ys compare the read_uhdm netlist to it.
module r_dec1h #(parameter int B = 3)
  (input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  always_comb
    for (int k = 0; k < 2**B; k++) y[k] = en && (sel == k);
endmodule

module r_dec1h_reg1 #(parameter int B = 3)
  (input  logic clk,
   input  logic rst,
   input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  logic [2**B-1:0] c_y;
  r_dec1h #(.B(B)) u0 (.sel(sel),
    .en(en),
    .y(c_y));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule

module mixlang_vhd_sv_vhd_dec1h_dir_reg_ref
  (input  logic clk,
   input  logic rst,
   input  logic [1:0] sel,
   input  logic en,
   output logic [3:0] y);
  r_dec1h_reg1 #(.B(2)) u0 (.clk(clk),
    .rst(rst),
    .sel(sel),
    .en(en),
    .y(y));
endmodule
