-- unsigned'(x"F8") is indexed 0 to 7: x'left is its MSB ('1'), x'high and
-- x'length - 1 its LSB ('0').  The fill for n >= 8 is that element.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_pkg_func_formal_attr_elem_pkg.all;
entity vhdl_pkg_func_formal_attr_elem is
  port (n  : in  std_logic_vector(3 downto 0);
        d  : in  std_logic_vector(7 downto 0);
        yl : out std_logic_vector(7 downto 0);
        yh : out std_logic_vector(7 downto 0);
        ym : out std_logic_vector(7 downto 0);
        yi : out std_logic_vector(7 downto 0);
        yd : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_pkg_func_formal_attr_elem is
begin
  yl <= std_logic_vector(fl(unsigned'(x"F8"), unsigned(n)));
  yh <= std_logic_vector(fh(unsigned'(x"F8"), unsigned(n)));
  ym <= std_logic_vector(fm(unsigned'(x"F8"), unsigned(n)));
  yi <= std_logic_vector(fi(unsigned'(x"F8"), unsigned(n)));
  -- a descending actual: x'left is its MSB
  yd <= std_logic_vector(fl(unsigned(d), unsigned(n)));
end architecture;
