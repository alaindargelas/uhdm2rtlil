module mixlang_sv_vhd_sv_stretch_gen_dir
  (input  logic clk,
   input  logic rst_n,
   input  logic [1:0] x,
   output logic [1:0] y);
  for (genvar i = 0; i < 2; i++) begin : gen_u
    stretch_dir1 #(.N(2*i+1), .CB(2)) u (.clk(clk),
      .rst_n(rst_n),
      .x(x[i]),
      .y(y[i]));
  end
endmodule
