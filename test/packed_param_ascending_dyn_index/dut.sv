// A dynamic index into a packed PARAMETER whose first dimension ascends
// (#2478): `logic [0:3][7:0]`'s element 0 is the leftmost, the top byte.
// The read used `r[addr*8 +: 8]`, as for `[3:0]`, and so read element
// 3 - addr.  The same for a `bit` table; a descending one is the control.
module packed_param_ascending_dyn_index (input logic [1:0] addr,
    output logic [7:0] vl, output logic [7:0] vb, output logic [7:0] vd,
    output logic [7:0] c1);
  typedef logic [0:3][7:0] tl;
  typedef bit [0:3][7:0] tb;
  typedef logic [3:0][7:0] td;
  localparam tl RL = '{8'h10, 8'h11, 8'h12, 8'h13};
  localparam tb RB = '{8'h20, 8'h21, 8'h22, 8'h23};
  localparam td RD = '{8'h33, 8'h32, 8'h31, 8'h30};
  assign vl = RL[addr];
  assign vb = RB[addr];
  assign vd = RD[addr];
  assign c1 = RL[1];
endmodule
