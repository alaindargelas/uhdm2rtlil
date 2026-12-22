-- A user "and" on an array of an enumeration, folded at compile time and
-- compared with a positional aggregate (NvcRegress operator2 check_3).
-- The result local is ranged by the formal (tmp : tv(x'range)): that range
-- is the ACTUAL's, ascending here.
entity vhdl_func_array_result_agg_cmp is
  port (
    p, q : in bit_vector(3 downto 0);
    y1, y2, y3, y4 : out bit_vector(3 downto 0));
end entity;

architecture rtl of vhdl_func_array_result_agg_cmp is
  type t is (A, B);
  type tv is array (integer range <>) of t;

  function "and"(x, y : t) return t is
  begin
    if x = y then
      return A;
    else
      return B;
    end if;
  end function;

  function "and"(x, y : tv) return tv is
    variable tmp : tv(x'range);
  begin
    for i in x'range loop
      tmp(i) := x(i) and y(i);
    end loop;
    return tmp;
  end function;
begin
  process (all) is
    variable xv, yv : tv(1 to 3);
  begin
    xv := (A, B, A);
    yv := (B, B, A);
    -- xv and yv = (B, A, A).
    if (xv and yv) = (B, A, A) then y1 <= p; else y1 <= q; end if;
    if (xv and yv) = (A, A, B) then y2 <= p; else y2 <= q; end if;
    if (xv and yv) /= (B, A, B) then y3 <= p xor q; else y3 <= q; end if;
    if (B, A, A) = (yv and xv) then y4 <= not p; else y4 <= q; end if;
  end process;
end architecture;
