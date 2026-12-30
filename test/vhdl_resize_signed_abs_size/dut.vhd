-- resize(signed(x), n) with abs() in n sign-extends (#2499): the abs of a
-- constant folds, so the size is a constant.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_resize_signed_abs_size is
  port (k  : in  std_logic_vector(7 downto 0);
        y1 : out std_logic_vector(15 downto 0);
        y2 : out std_logic_vector(15 downto 0);
        y3 : out std_logic_vector(15 downto 0));
end entity;
architecture rtl of vhdl_resize_signed_abs_size is
begin
  y1 <= std_logic_vector(unsigned(resize(signed(k), maximum(16, 8))));
  y2 <= std_logic_vector(unsigned(resize(signed(k), abs(7 - 0) + 9)));
  y3 <= std_logic_vector(unsigned(resize(signed(k), abs(0 - 7) + 9)));
end architecture;
