-- numeric_std "+" / "-" (unsigned / signed with a natural) is as wide as its
-- vector operand and wraps, also inside a comparison (#2182): the sum was
-- compared at the literal's 64 bits, so x = 254, a = 3 read FALSE.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_numeric_add_in_compare is
  port (x, a : in std_logic_vector(7 downto 0);
        s    : in signed(7 downto 0);
        eq_add, eq_sub, lt_sub : out boolean);
end entity;
architecture rtl of vhdl_numeric_add_in_compare is
begin
  eq_add <= unsigned(a) = unsigned(x) + 5;
  eq_sub <= unsigned(a) = unsigned(x) - 5;
  lt_sub <= s - 1 < signed(a);
end architecture;
