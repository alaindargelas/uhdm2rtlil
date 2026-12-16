-- An array whose element is itself an array of vectors (#2136):
-- `m(i)(j)` selected BIT j of the row m(i) instead of its element j, on
-- writes and reads.  The rows are read back permuted.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_array_of_array_elem is
  port (din : in  std_logic_vector(7 downto 0);
        y   : out std_logic_vector(7 downto 0);
        z   : out std_logic);
end entity;

architecture rtl of vhdl_array_of_array_elem is
  type row_t is array (0 to 1) of std_logic_vector(1 downto 0);
  type mat_t is array (0 to 1) of row_t;
  signal m : mat_t;
begin
  m(0)(0) <= din(1 downto 0);
  m(0)(1) <= din(3 downto 2);
  m(1)(0) <= din(5 downto 4);
  m(1)(1) <= din(7 downto 6);
  y <= m(0)(1) & m(1)(0) & m(0)(0) & m(1)(1);
  z <= '1' when m(1)(0) = "10" else '0';
end architecture;
