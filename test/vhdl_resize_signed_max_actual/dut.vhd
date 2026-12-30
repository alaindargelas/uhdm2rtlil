-- resize(signed(x), n) in a function, n passed as the predefined
-- maximum(...), sign-extends (#2500).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_resize_signed_max_actual is
  port (a  : in  std_logic_vector(7 downto 0);
        y1 : out std_logic_vector(9 downto 0);
        y2 : out std_logic_vector(9 downto 0));
end entity;
architecture rtl of vhdl_resize_signed_max_actual is
  function sx(x : unsigned; n : natural) return unsigned is
  begin
    return unsigned(resize(signed(x), n));
  end function;
begin
  y1 <= std_logic_vector(sx(unsigned(a), maximum(10, 8)));
  y2 <= std_logic_vector(sx(unsigned(a), 10));
end architecture;
