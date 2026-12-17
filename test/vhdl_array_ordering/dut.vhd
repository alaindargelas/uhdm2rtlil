-- Ordering operators of a one-dimensional array of integers (#2208): element
-- by element from the LEFT, each element compared signed, a proper prefix
-- ordering before the longer array, whatever the direction of the range.
entity vhdl_array_ordering is
  port (a, b, c, d                         : in  integer range -8 to 7;
        lt_o, le_o, gt_o, ge_o, pfx_o, dsc_o : out boolean);
end entity;
architecture rtl of vhdl_array_ordering is
  signal v, w : integer_vector(0 to 1);
  signal z    : integer_vector(1 downto 0);
begin
  v <= (a, b);
  w <= (c, d);
  z <= (c, d);
  lt_o  <= v < w;
  le_o  <= v <= w;
  gt_o  <= v > (c, d);
  ge_o  <= v >= w;
  pfx_o <= v < (0 => c);
  dsc_o <= z < v;
end architecture;
