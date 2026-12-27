-- An array SLICE assigned whole copies by POSITION, left element to left
-- element: `t3 := d(7 downto 5)` into an ascending t3 is t3(0) = d(7).  The
-- slice was copied lowest index to lowest index, reversed (#2472).
entity vhdl_array_desc_slice_positional is
  port (a, b : in integer range 0 to 15;
        y0, y1, y2, y3, y4, y5 : out integer range 0 to 15);
end entity;
architecture x of vhdl_array_desc_slice_positional is
  type int_array is array (integer range <>) of integer;
begin
  process (all) is
    variable d : int_array(7 downto 4);
    variable u : int_array(1 to 4);
    variable t3 : int_array(0 to 2);
    variable t4 : int_array(2 downto 0);
    variable t5 : int_array(5 downto 4);
  begin
    d := (a, 9, b, 11);
    u := (b, a, 15 - a, 3);
    t3 := d(7 downto 5);     -- descending into ascending: reversed
    t4 := d(7 downto 5);     -- same direction: unchanged
    t5 := u(2 to 3);         -- ascending into descending: reversed
    y0 <= t3(0);
    y1 <= t3(2);
    y2 <= t4(2);
    y3 <= t4(0);
    y4 <= t5(5);
    y5 <= t5(4);
  end process;
end architecture;
