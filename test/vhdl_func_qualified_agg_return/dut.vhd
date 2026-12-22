-- A function returning a QUALIFIED aggregate of a constrained ascending
-- array type (`return int_vec_3'(a, b, c);`, NvcRegress func7): folded
-- (constant actuals) and inlined (signal actuals), its element 0 is the
-- aggregate's LEFT element, and compared with an aggregate it is equal
-- element by element.
entity vhdl_func_qualified_agg_return is
  port (p, q, r : in integer range 0 to 15;
        y0, y1, y2 : out integer range 0 to 15;
        y3 : out integer range 0 to 31;
        y4 : out integer range 0 to 15;
        z1 : out boolean);
end entity;

architecture rtl of vhdl_func_qualified_agg_return is
  type int_vector is array (natural range <>) of integer range 0 to 15;
  subtype int_vec_3 is int_vector(0 to 2);

  function get_ints(a, b, c : integer) return int_vec_3 is
  begin
    return int_vec_3'(a, b, c);
  end function;
begin
  process (all) is
    variable v, w : int_vec_3;
  begin
    v := get_ints(p, q, r);           -- inlined
    y0 <= v(0); y1 <= v(1); y2 <= v(2);
    w := get_ints(1, 2, 3);           -- folded
    y3 <= w(0) + p;
    if get_ints(4, 5, 6) = (4, 5, 6) then y4 <= p; else y4 <= q; end if;
    z1 <= get_ints(p, q, r) = (q, p, r);
  end process;
end architecture;
