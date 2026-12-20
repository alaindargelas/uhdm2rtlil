-- A width from REAL arithmetic Surelog leaves unfolded (#2313): read_uhdm
-- has no real arithmetic, so L = integer(ceil(9.9)) = 10 is unknown and the
-- read is refused (it was X, and a (L-1 downto 2) port was built from it).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_real_math_const_refused is
  port (a : in std_logic_vector(31 downto 0); y : out std_logic_vector(31 downto 0));
end entity;
architecture rtl of vhdl_real_math_const_refused is
  constant L : positive := integer(ieee.math_real.ceil(9.9));
begin
  y <= (31 downto L => '0') & a(L-1 downto 0);
end architecture;
