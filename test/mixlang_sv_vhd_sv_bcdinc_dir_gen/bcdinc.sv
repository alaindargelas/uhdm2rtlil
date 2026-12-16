module bcdinc #(parameter int ND = 2)
  (input  logic [4*ND-1:0] d,
   input  logic ci,
   output logic [4*ND-1:0] q,
   output logic co);
  always_comb begin
    logic c;
    c = ci;
    for (int k = 0; k < ND; k++) begin
      if (c && d[4*k +: 4] >= 4'd9) q[4*k +: 4] = 4'd0;
      else begin
        q[4*k +: 4] = d[4*k +: 4] + 4'(c);
        c = 1'b0;
      end
    end
    co = c;
  end
endmodule
