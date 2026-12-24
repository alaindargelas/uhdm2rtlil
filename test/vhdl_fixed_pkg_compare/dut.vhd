-- fixed_pkg comparisons (= /= < <= > >=), which Surelog binds to their
-- package bodies since #4892: operands of different ranges aligned at the
-- binary point, sfixed compared signed.  Inlined, the bodies read 'high /
-- 'low attributes the reader does not fold.
library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;

entity vhdl_fixed_pkg_compare is
  port (a : in  std_logic_vector(3 downto 0);   -- sfixed(1 downto -2)
        b : in  std_logic_vector(4 downto 0);   -- sfixed(3 downto -1)
        u : in  std_logic_vector(3 downto 0);   -- ufixed(2 downto -1)
        v : in  std_logic_vector(2 downto 0);   -- ufixed(1 downto -1)
        y : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl_fixed_pkg_compare is
  signal fa : sfixed(1 downto -2);
  signal fb : sfixed(3 downto -1);
  signal fu : ufixed(2 downto -1);
  signal fv : ufixed(1 downto -1);
  function bl(x : boolean) return std_logic is
  begin
    if x then return '1'; end if;
    return '0';
  end function;
begin
  fa <= to_sfixed(a, 1, -2);
  fb <= to_sfixed(b, 3, -1);
  fu <= to_ufixed(u, 2, -1);
  fv <= to_ufixed(v, 1, -1);
  y(0) <= bl(fa = fb);
  y(1) <= bl(fa /= fb);
  y(2) <= bl(fa < fb);
  y(3) <= bl(fa <= fb);
  y(4) <= bl(fa > fb);
  y(5) <= bl(fa >= fb);
  y(6) <= bl(fu < fv);
  y(7) <= bl(fu = fv);
end architecture;
