-- Elements of a record / array aggregate that are narrow SIGNED integers
-- are extended to the element type's width with their sign (#2191):
-- r <= (v, w) read r.x = 213 for v = -43, and (others => n) on an
-- integer_vector replicated bit 0 of n.
entity vhdl_aggregate_signed_elems is
  port (v, w   : in  integer range -100 to 100;
        n      : in  integer range -1000 to 1000;
        rx, ry : out integer range -100 to 100;
        e1, e3 : out integer range -1000 to 1000;
        same   : out boolean);   -- r = (v, w) as a record compare
end entity;
architecture x of vhdl_aggregate_signed_elems is
  type rec is record x, y : integer; end record;
  signal r  : rec;
  signal iv : integer_vector(1 to 3);
begin
  r <= (v, w);
  rx <= r.x;
  ry <= r.y;
  iv <= (others => n);
  e1 <= iv(1);
  e3 <= iv(3);
  same <= r = (v, n);
end architecture;
