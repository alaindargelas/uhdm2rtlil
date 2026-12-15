-- VHDL-2008 matching equality with a '-' don't-care in the constant
-- (#2104): `a ?= "1-0-"` ignores a(2) and a(0).  A plain $eq compared the
-- '-' bits (Surelog's x) as literal x and never matched.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_match_eq_dontcare is
  port (a : in  std_logic_vector(3 downto 0);
        b : in  std_logic_vector(3 downto 0);
        y : out std_logic;
        z : out std_logic;
        w : out std_logic);
end entity;

architecture rtl of vhdl_match_eq_dontcare is
begin
  y <= a ?= "1-0-";
  z <= "--11" ?/= a;
  w <= (a ?= b) and (b(0) ?= '1');
end architecture;
