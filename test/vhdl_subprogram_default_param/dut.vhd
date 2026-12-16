-- A subprogram call that omits a DEFAULTED parameter must use its default
-- (#2150), whether left out or associated with `open`.  Surelog did not
-- carry the default, so the omitted formal read an undriven wire named
-- after it.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_subprogram_default_param is
  port (a      : in  unsigned(3 downto 0);
        y1, y2 : out unsigned(3 downto 0);
        y3     : out unsigned(3 downto 0);
        z1, z2 : out unsigned(3 downto 0));
end entity;
architecture rtl of vhdl_subprogram_default_param is
  function addk(x : unsigned(3 downto 0); k : natural := 1) return unsigned is
  begin
    return x + k;
  end function;
  procedure bump(signal s : in unsigned(3 downto 0); variable t : out unsigned(3 downto 0);
                 step : natural := 2) is
  begin
    t := s + step;
  end procedure;
begin
  y1 <= addk(a);
  y2 <= addk(a, 3);
  y3 <= addk(x => a, k => open);
  process (all)
    variable t1, t2 : unsigned(3 downto 0);
  begin
    bump(a, t1);
    bump(a, t2, 5);
    z1 <= t1;
    z2 <= t2;
  end process;
end architecture;
