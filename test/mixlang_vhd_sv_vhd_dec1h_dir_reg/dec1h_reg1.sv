module dec1h_reg1 #(parameter int B = 3)
  (input  logic clk,
   input  logic rst,
   input  logic [B-1:0] sel,
   input  logic en,
   output logic [2**B-1:0] y);
  logic [2**B-1:0] c_y;
  dec1h #(.B(B)) u0 (.sel(sel),
    .en(en),
    .y(c_y));
  always_ff @(posedge clk or posedge rst)
    if (rst) begin
      y <= '0;
    end else begin
      y <= c_y;
    end
endmodule
