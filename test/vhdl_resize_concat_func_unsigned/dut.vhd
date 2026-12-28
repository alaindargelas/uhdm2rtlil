-- resize of a concatenation whose left operand is a function returning
-- UNSIGNED: numeric_std's UNSIGNED resize, zero-extended (#2484).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_resize_concat_func_unsigned is
  port (b : in  std_logic;
        y : out std_logic_vector(3 downto 0);
        z : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_resize_concat_func_unsigned is
  function u(x : std_logic) return unsigned is
    variable r : unsigned(0 downto 0);
  begin
    r(0) := x;
    return r;
  end function;
begin
  y <= std_logic_vector(resize(u(b) & unsigned'("0"), 4));
  z <= std_logic_vector(resize(unsigned'(b & '0'), 4));
end architecture;
