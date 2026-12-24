-- A VHDL array concatenation whose operands are AGGREGATES (`x := (6 => 7)
-- & (6 => 2, 7 => 9)`): each operand is an array value, its left element
-- (the lowest choice of an ascending index subtype) at the low end, every
-- element at the target's element width.  The named aggregate came out
-- reversed, x = (7, 9, 2), and `(6 => a)` kept the width of a, so every later
-- element was misaligned (NvcRegressCob agg3 check_1).  nvc at a = 42:
-- y = 49 44 51, z = 42 44 51, p = 42 47 48.
entity vhdl_concat_named_aggregate is
  port (a : in integer range -1000 to 1000;
        y1, y2, y3, z1, z2, z3, p1, p2, p3 : out integer);
end entity;

architecture rtl of vhdl_concat_named_aggregate is
  type int_array is array (integer range <>) of integer;
begin
  process (all) is
    variable x, w, v : int_array(1 to 3);
  begin
    x := (6 => 7) & (6 => 2, 7 => 9);
    y1 <= x(1) + a; y2 <= x(2) + a; y3 <= x(3) + a;
    w := (6 => a) & (7 => 9, 6 => 2);
    z1 <= w(1); z2 <= w(2) + a; z3 <= w(3) + a;
    v := (0 => a) & (5, 6);
    p1 <= v(1); p2 <= v(2) + a; p3 <= v(3) + a;
  end process;
end architecture;
