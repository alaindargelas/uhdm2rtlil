-- A SLICE of an array variable compared with an aggregate (#2437): the
-- slice holds its lowest index at the LSB, the untyped aggregate packed
-- its first element at the MSB, so `q(1 to 2) = (1 => 1, 2 => 2)` never
-- matched and folded to FALSE (GhdlVests tc1069).  Equality is element by
-- element, left to right.  A slice of a DESCENDING process variable read
-- the elements at the wrong end too (v := d(4 downto 3) read d(2), d(1)).
entity vhdl_slice_agg_compare is
  port (a, b : in integer range 0 to 15;
        y1, y2, y3, y4 : out boolean;
        p4, p3 : out integer range 0 to 15);
end entity;
architecture rtl of vhdl_slice_agg_compare is
  type iv is array (natural range <>) of integer range 0 to 15;
  subtype a8 is iv (1 to 8);
  subtype d4 is iv (4 downto 1);
  subtype d2 is iv (4 downto 3);
begin
  process (all)
    variable q : a8;
    variable d : d4;
    variable v : d2;
  begin
    q := (others => 0);
    q(1) := a;
    q(2) := b;
    d := (others => 0);
    d(4) := a;
    d(3) := b;
    y1 <= q(1 to 2) = (1 => 3, 2 => 5);
    y2 <= q(1 to 2) = (3, 5);
    y3 <= d(4 downto 3) = (3, 5);
    y4 <= q(2 to 3) /= (5, 0);
    v := d(4 downto 3);
    p4 <= v(4); p3 <= v(3);
  end process;
end architecture;
