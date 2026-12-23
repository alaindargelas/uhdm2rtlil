-- A width from REAL arithmetic Surelog leaves unfolded: L =
-- integer(ceil(9.9)) = 10, computed exactly as an IEEE double (#2321).  It
-- was refused (#2313), and before that X, with a (L-1 downto 2) port built
-- from it.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_real_math_const_width is
  port (a : in std_logic_vector(31 downto 0); y : out std_logic_vector(31 downto 0));
end entity;
architecture rtl of vhdl_real_math_const_width is
  constant L : positive := integer(ieee.math_real.ceil(9.9));
begin
  y <= (31 downto L => '0') & a(L-1 downto 0);
end architecture;
