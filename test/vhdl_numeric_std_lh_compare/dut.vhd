-- numeric_std's "=" / "/=" map both operands through TO_01, which reads 'L'
-- and 'H' as '0' and '1' -- read_uhdm's own 1-bit encoding -- so a compare
-- of an UNSIGNED / SIGNED with an L/H literal, or of a SIGNED that may hold
-- 'H', is exact and is not refused (#2577).  The predefined "=" of
-- std_logic_vector, where 'H' is not '1', still is
-- (vhdl_std_ulogic_meta_h_refused, vhdl_numeric_user_type_lh_refused).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_numeric_std_lh_compare is
  port (a : in std_logic_vector(3 downto 0);
        s : in std_logic;
        y : out std_logic_vector(3 downto 0));
end vhdl_numeric_std_lh_compare;

architecture rtl of vhdl_numeric_std_lh_compare is
  signal u : unsigned(3 downto 0);
  signal w : signed(3 downto 0);
begin
  u <= unsigned(a);
  w <= signed(a(3 downto 1) & 'H') when s = '1' else signed(a);   -- may hold 'H'
  y(0) <= '1' when u = "00HH" else '0';
  y(1) <= '1' when unsigned(a) /= "0H0L" else '0';
  y(2) <= '1' when w = "HLL1" else '0';
  y(3) <= '1' when w = signed(a) else '0';
end rtl;
