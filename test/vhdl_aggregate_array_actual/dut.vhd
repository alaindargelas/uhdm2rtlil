-- A positional aggregate passed straight to a function formal of an
-- array-of-vectors type (#2135): each element at the element width, the
-- leftmost element at the type's left index.  A return inside an if arm
-- sizes an unconstrained result as a top-level one does.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_aggregate_array_actual is
  port (a, b, c, d : in  unsigned(3 downto 0);
        s          : in  unsigned(1 downto 0);
        y0, y3     : out unsigned(3 downto 0);
        ys, yd     : out unsigned(3 downto 0);
        yq, yp, yr : out unsigned(3 downto 0));
end entity;

architecture rtl of vhdl_aggregate_array_actual is
  type quad_t  is array (0 to 3) of unsigned(3 downto 0);
  type dquad_t is array (3 downto 0) of unsigned(3 downto 0);
  type pair_t  is array (0 to 1) of unsigned(3 downto 0);
  signal pp : pair_t;

  function el(v : quad_t; i : natural) return unsigned is
  begin
    return v(i);
  end function;

  function eld(v : dquad_t; i : natural) return unsigned is
  begin
    return v(i);
  end function;

  function pick(p : pair_t; sel : std_logic) return unsigned is
  begin
    if sel = '1' then
      return p(1);
    else
      return p(0);
    end if;
  end function;
begin
  y0 <= el((a, b, c, d), 0);
  y3 <= el((a, b, c, d), 3);
  ys <= el((a, b, c, d), to_integer(s));
  yd <= eld((a, b, c, d), to_integer(s));
  yq <= pick((a, b), s(1));
  -- a return in each arm sizes the unconstrained result too
  pp <= (c, d);
  yr <= pick(pp, s(0));

  process (a, b, c, d, s)
    variable t : unsigned(3 downto 0);
  begin
    t  := el((d, c, b, a), to_integer(s));
    yp <= t + 1;
  end process;
end architecture;
