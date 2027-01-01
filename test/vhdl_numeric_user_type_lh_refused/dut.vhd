-- A type of the design's OWN named `unsigned` has the predefined array "=",
-- under which 'H' is not '1': read_uhdm's 1-bit encoding (L and H as 0 and
-- 1) cannot tell them apart, so the compare stays refused.  Passing twin,
-- numeric_std's UNSIGNED: vhdl_numeric_std_lh_compare (#2577).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_numeric_user_type_lh_refused is
  port (a : in std_logic_vector(3 downto 0);
        y : out std_logic);
end vhdl_numeric_user_type_lh_refused;

architecture rtl of vhdl_numeric_user_type_lh_refused is
  type unsigned is array (natural range <>) of std_logic;
  signal u : unsigned(3 downto 0);
begin
  u <= unsigned(a);
  y <= '1' when u = "00HH" else '0';
end rtl;
