-- std_logic_signed's "+" / "-" on std_logic_vector operands of different
-- lengths: signed, the shorter operand sign-extended to the longer one.
-- Bound as calls of the package functions, their bodies size the result by
-- maximum(L'length, R'length), std_logic_signed's own MAXIMUM of two
-- INTEGER (#2568); as operations, signed.  nvc 1.23.1: a = x"05", b = x"1"
-- gives s = x"06", d = x"04"; a = x"01", b = x"F" gives s = x"00", d = x"02".
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;

entity vhdl_synopsys_signed_add_sub is
  port (a    : in  std_logic_vector(7 downto 0);
        b    : in  std_logic_vector(3 downto 0);
        s, d : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl_synopsys_signed_add_sub is
begin
  s <= a + b;
  d <= a - b;
end architecture;
