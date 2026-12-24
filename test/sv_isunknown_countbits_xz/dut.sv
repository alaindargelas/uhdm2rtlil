// $isunknown / $countbits over values that hold x or z.  A constant x bit
// beside signal bits read as known ($isunknown({s, 1'bx}) was 0), a constant
// x bit counted as a 0 ($countbits(.., '0) was the complement of the 1s),
// and x / z control values counted nothing.
module sv_isunknown_countbits_xz(input logic [2:0] s, output logic u, output logic k,
                                 output logic [3:0] n0, output logic [3:0] nx,
                                 output logic [3:0] n1);
  assign u  = $isunknown({s, 1'bx});
  assign k  = $isunknown({s, 1'b0});
  assign n0 = $countbits({3'b000, 1'bx}, '0);
  assign nx = $countbits({2'b10, 2'bxz}, 1'bx, 1'bz);
  assign n1 = $countbits({s, 1'bx}, '1);
endmodule
