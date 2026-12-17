-- An aggregate compared with a vector takes the vector's width (#2178):
-- `a = (a'range => '1')` was `a == 4'b0001`.  (`(others => '1')` there is
-- illegal, LRM 9.3.3 -- nvc rejects it, GHDL accepts it -- and is sized the
-- same way.)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_aggregate_compare_width is
  port (a       : in  unsigned(3 downto 0);
        y, z    : out std_logic;     -- a is all ones, two spellings
        nz      : out std_logic);    -- a is not all zeros
end entity;
architecture rtl of vhdl_aggregate_compare_width is
begin
  y  <= '1' when a = (a'range => '1') else '0';
  z  <= '1' when a = (3 downto 0 => '1') else '0';
  nz <= '1' when a /= (a'range => '0') else '0';
end architecture;
