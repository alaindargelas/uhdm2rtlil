-- A record aggregate written into one element of a record-array variable,
-- named or positional, in a process and in an inlined function, and field
-- writes r(1).a := ... in an inlined function (#2429).  The aggregate read
-- as its first value alone, sized to the whole record (field a 0, field b
-- the value of a); the function's field writes were dropped.  dr is
-- descending: the array keeps its lowest index at the LSB either way.
entity vhdl_record_array_elem_aggregate_write is
  port (x : in integer range -1000 to 1000;
        p1a, p1b, p2a, p2b, d0a, d2b : out integer range -4096 to 4095;
        f_named, f_pos, f_field : out integer range -4096 to 4095);
end entity;

architecture rtl of vhdl_record_array_elem_aggregate_write is
  type rec is record a : integer range -4096 to 4095; b : integer range -4096 to 4095; end record;
  type rarr is array (0 to 2) of rec;
  type rdesc is array (2 downto 0) of rec;

  function fn (v : integer range -1000 to 1000; form : integer) return integer is
    variable r : rarr := (others => (a => 0, b => 0));
  begin
    if form = 0 then
      r(1) := (a => v + 1, b => v + 2);
      r(2) := (a => v + 3, b => v + 4);
    elsif form = 1 then
      r(1) := (v + 5, v + 6);
      r(2) := (v + 7, v + 8);
    else
      r(1).a := v + 9;  r(1).b := v + 10;
      r(2).a := v + 11; r(2).b := v + 12;
    end if;
    return r(1).b * 2 + r(2).a;
  end function;
begin
  process (all)
    variable r : rarr;
    variable dr : rdesc;
  begin
    r(1) := (a => x + 1, b => x + 2);
    r(2) := (x + 3, x + 4);
    dr(0) := (a => x + 5, b => x + 6);
    dr(2) := (x + 7, x + 8);
    p1a <= r(1).a; p1b <= r(1).b; p2a <= r(2).a; p2b <= r(2).b;
    d0a <= dr(0).a; d2b <= dr(2).b;
  end process;
  f_named <= fn(x, 0);
  f_pos   <= fn(x, 1);
  f_field <= fn(x, 2);
end architecture;
