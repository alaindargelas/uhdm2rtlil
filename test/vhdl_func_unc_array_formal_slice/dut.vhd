-- A function returning a SLICE of an unconstrained array formal
-- (`return x(l to r)`, NvcRegress func4).  The slice is that many elements
-- of the formal, in the actual's range: measured by the return type it was
-- one element, and cut as bits it took bits l..r of element 1.
entity vhdl_func_unc_array_formal_slice is
  port (sel : in boolean;
        a   : in integer range 0 to 15;
        y0, y1, y2, y3, y4, y5, y6 : out integer range 0 to 15);
end entity;
architecture a of vhdl_func_unc_array_formal_slice is
  type int_array is array (integer range <>) of integer;
  function cut(x : int_array; l, r : integer) return int_array is
  begin
    return x(l to r);
  end function;
  function cutd(x : int_array; l, r : integer) return int_array is
  begin
    return x(l downto r);
  end function;
  constant c : int_array(1 to 4) := (12, 13, 14, 15);
begin
  process (all) is
    variable v : int_array(1 to 4);
    variable tmp, t2 : int_array(1 to 2);
    variable d : int_array(7 downto 4);
    variable t3 : int_array(0 to 2);
  begin
    if sel then v := (1, 2, a, 15 - a); else v := (5, 6, 7, 8); end if;
    tmp := cut(v, 3, 4);
    y0 <= tmp(1);
    y1 <= tmp(2);
    t2 := cut(c, 2, 3);      -- folded: a constant actual
    if sel then y2 <= t2(1); y3 <= a; else y2 <= a; y3 <= t2(2); end if;
    -- a select of the folded result, in the slice's range (2 to 3)
    if sel then y4 <= cut(c, 2, 3)(3); else y4 <= a; end if;
    -- a DESCENDING slice: its left element d(7) is t3(0)
    d := (a, 9, 15 - a, 11);
    t3 := cutd(d, 7, 5);
    y5 <= t3(0);
    y6 <= t3(2);
  end process;
end architecture;
