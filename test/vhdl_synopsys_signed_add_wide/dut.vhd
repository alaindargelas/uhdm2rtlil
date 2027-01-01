-- std_logic_signed's "+" of a 100-bit and a 4-bit std_logic_vector.  Bound
-- as a call of the package function, its body sizes the result by
-- maximum(L'length, R'length), the package's own MAXIMUM of two INTEGER;
-- it returned nothing and the sum read as 0 (#2568), and 100 must not read
-- as negative in a 7-bit width (#2209).  nvc 1.23.1: a = 2**99 + 1,
-- b = x"F" gives 2**99; a = 5, b = 3 gives 8; a = 2**99 - 1, b = 1
-- gives 2**99.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;
entity vhdl_synopsys_signed_add_wide is
  port (a : in std_logic_vector(99 downto 0); b : in std_logic_vector(3 downto 0);
        s : out std_logic_vector(99 downto 0));
end entity;
architecture rtl of vhdl_synopsys_signed_add_wide is
begin
  s <= a + b;
end architecture;
