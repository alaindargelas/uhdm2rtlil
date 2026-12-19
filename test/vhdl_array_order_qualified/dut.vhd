-- Ordering of a QUALIFIED aggregate against an integer_vector (#2208,
-- Vhdl2019Cob real5): `integer_vector'(a, b) < v` is lexicographic, and a
-- proper prefix orders before the longer array.  The qualified expression
-- was compared as packed bits.
entity vhdl_array_order_qualified is
  port ( a, b, c, d, e : in integer range -100 to 100;
         lt, ge, gt : out boolean );
end entity;
architecture rtl of vhdl_array_order_qualified is
  signal v : integer_vector(1 to 3);
begin
  v <= (c, d, e);
  lt <= integer_vector'(a, b) < v;
  ge <= v >= integer_vector'(a, b);
  gt <= integer_vector'(a, b, c, d) > v;
end architecture;
