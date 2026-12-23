-- A function over an unconstrained array whose result is a local
-- `variable tmp : tv(x'range)`, called on DESCENDING (3 downto 1) objects
-- (#2433).  Both paths returned the elements reversed:
--   * inlined (s is an input), an array of ONE-BIT (enum) elements: the
--     local keeps its left element at the low end, the vector result its
--     lowest index -- r := dv and ev read r(1) for r(3);
--   * folded (constant actuals), integer elements: the evaluator reversed
--     a descending object actual on binding it, so x(1) read dv(3).
-- nvc: at s = '1', r = (B, B, A); rc = (11, 6, 1).
entity vhdl_func_desc_actual_return is
  port (s : in bit; k : in integer range 0 to 15;
        r3, r2, r1, g1 : out boolean;
        c3, c2, c1 : out integer range 0 to 31);
end entity;
architecture rtl of vhdl_func_desc_actual_return is
  type t is (A, B);
  type tv is array (integer range <>) of t;
  type iv is array (integer range <>) of integer range 0 to 15;
  function "and"(x, y : t) return t is
  begin if x = y then return A; else return B; end if; end function;
  function "and"(x, y : tv) return tv is
    variable tmp : tv(x'range);
  begin
    for i in x'range loop tmp(i) := x(i) and y(i); end loop;
    return tmp;
  end function;
  function "+"(x, y : iv) return iv is
    variable tmp : iv(x'range);
  begin
    for i in x'range loop tmp(i) := x(i) + y(i); end loop;
    return tmp;
  end function;
  function to_t(v : bit) return t is
  begin if v = '1' then return B; else return A; end if; end function;
begin
  process (all) is
    variable dv, ev, r : tv(3 downto 1);
    variable di, ei, rc : iv(3 downto 1);
  begin
    dv := (to_t(s), A, B);
    ev := (A, to_t(s), to_t(s));
    r := dv and ev;
    r3 <= r(3) = B; r2 <= r(2) = B; r1 <= r(1) = B;
    g1 <= (dv and ev) = (B, B, A);
    di := (3, 2, 1);
    ei := (8, 4, 0);
    rc := di + ei;
    c3 <= rc(3) + k; c2 <= rc(2) + k; c1 <= rc(1) + k;
  end process;
end architecture;
