-- A procedure writing a SLICE of an array formal: copied by position, left
-- element to left element.  `x(0 downto -3) := y` with y bound to an
-- ascending actual reverses (NvcRegress array5); `v(1 downto 0) := d` with
-- d bound to a descending one does not (GhdlGna bug0117 repro12).  The
-- slice was cut as bits of the formal.
entity vhdl_proc_formal_slice_write is
  port (a, b : in integer range 0 to 15;
        y0, y1, y2, y3, y4, y5 : out integer range 0 to 15);
end entity;
architecture x of vhdl_proc_formal_slice_write is
  type int_vec is array (integer range <>) of integer;
  procedure negative_range (x : out int_vec; y : in int_vec) is
  begin
    x(0 downto -x'length + 1) := y;
  end procedure;
  procedure assign (v : inout int_vec; d : int_vec) is
  begin
    v(d'length - 1 downto 0) := d;
  end procedure;
begin
  process (all) is
    variable p : int_vec(0 downto -3);
    variable q : int_vec(0 to 3);
    variable v1 : int_vec(2 downto 0);
    variable v0 : int_vec(1 downto 0);
  begin
    q := (a, 2, b, 15 - b);
    negative_range(p, q);
    y0 <= p(0);
    y1 <= p(-2);
    v0 := (a, b);
    v1 := (15 - b, 15 - a, 3);
    assign(v1, v0);
    y2 <= v1(2);
    y3 <= v1(1);
    y4 <= v1(0);
    y5 <= p(-3);
  end process;
end architecture;
