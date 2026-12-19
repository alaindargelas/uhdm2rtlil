// A VHDL output port of type `array (0 to 1) of record`, read in SV through
// the VHDL package (#2197).  SV sees `typedef pair_t pair_arr [0:1]`, whose
// dims are on the typedef's array_typespec: taken for a dimensionless packed
// vector, the ascending VHDL port was associated element-REVERSED and
// prs[0] read the VHDL prs(1).
module mixif_typedef_array_record_port import typ_pkg::*;
  (input logic en, input logic [7:0] n, p,
   output logic [7:0] lo0, hi0, lo1, hi1);
  pair_arr prs;
  logic [7:0] pp;
  assign pp = (p == 8'd0) ? 8'd1 : p;
  typ_ent i_typ (.en(en), .n(int'(n)), .p(int'(pp)), .prs(prs));
  assign lo0 = prs[0].lo[7:0];
  assign hi0 = prs[0].hi[7:0];
  assign lo1 = prs[1].lo[7:0];
  assign hi1 = prs[1].hi[7:0];
endmodule
