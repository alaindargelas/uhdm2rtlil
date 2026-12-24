-- A design function on a user array type whose result variable takes the
-- range of a formal (`variable tmp : tv(x'range)`, NvcRegress operator2):
-- the call's value takes the range, so the direction and the lowest index,
-- of the actual.  `(xv and yv) = (B, A)` compared the aggregate the wrong way
-- round, and `"and"(pv, qv)(5)` read the wrong element.  Checks 6 to 8 do the
-- same on DESCENDING actuals (`tv(3 downto 1)`, `tv(7 downto 5)`, #2433).
entity vhdl_user_array_call_formal_range is
  port (s : in bit;
        check_1, check_2, check_3, check_4, check_5,
        check_6, check_7, check_8 : out boolean);
end entity;
architecture rtl of vhdl_user_array_call_formal_range is
  type t is (A, B);
  type tv is array (integer range <>) of t;
  function "and"(x, y : t) return t is
  begin
    if x = y then return A; else return B; end if;
  end function;
  function "and"(x, y : tv) return tv is
    variable tmp : tv(x'range);
  begin
    for i in x'range loop
      tmp(i) := x(i) and y(i);
    end loop;
    return tmp;
  end function;
  function to_t(v : bit) return t is
  begin
    if v = '1' then return B; else return A; end if;
  end function;
begin
  process (all) is
    variable xv, yv : tv(1 to 2);
    variable pv, qv : tv(5 to 7);
    variable dv, ev : tv(3 downto 1);
    variable pd, qd : tv(7 downto 5);
  begin
    xv := (A, B);
    yv := (B, B);
    check_1 <= (xv and yv) = (B, A);
    check_2 <= (xv and yv) = tv'(B, A);
    check_3 <= "and"(xv, yv)(1) = B and "and"(xv, yv)(2) = A;
    pv := (to_t(s), A, B);
    qv := (A, A, A);
    check_4 <= (pv and qv) = (to_t(s), A, B);
    check_5 <= "and"(pv, qv)(5) = to_t(s) and "and"(pv, qv)(7) = B;
    dv := (A, B, to_t(s));
    ev := (B, B, A);
    check_6 <= (dv and ev) = (B, A, to_t(s));
    check_7 <= "and"(dv, ev)(3) = B and "and"(dv, ev)(2) = A and "and"(dv, ev)(1) = to_t(s);
    pd := (B, to_t(s), A);
    qd := (A, A, A);
    check_8 <= "and"(pd, qd)(7) = B and "and"(pd, qd)(6) = to_t(s) and "and"(pd, qd)(5) = A;
  end process;
end architecture;
