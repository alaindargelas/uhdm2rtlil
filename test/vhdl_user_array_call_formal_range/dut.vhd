-- A design function on a user array type whose result variable takes the
-- range of a formal (`variable tmp : tv(x'range)`, NvcRegress operator2):
-- the call's value takes the range, so the direction and the lowest index,
-- of the actual.  `(xv and yv) = (B, A)` compared the aggregate the wrong way
-- round, and `"and"(pv, qv)(5)` read the wrong element.  (On a DESCENDING
-- actual the inlined body itself computes the elements reversed, #2433.)
entity vhdl_user_array_call_formal_range is
  port (s : in bit;
        check_1, check_2, check_3, check_4, check_5 : out boolean);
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
  end process;
end architecture;
