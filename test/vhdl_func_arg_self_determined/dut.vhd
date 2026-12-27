-- A sum of resized literals passed to a function: the actual is
-- self-determined, not sized by the one-bit target (#2485).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_func_arg_self_determined is
  port (s   : in  std_logic_vector(3 downto 0);
        eq1 : out std_logic;
        eq2 : out std_logic);
end entity;

architecture rtl of vhdl_func_arg_self_determined is
  function u(x : std_logic_vector) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    r := unsigned(x);
    return r;
  end function;
  function same(a, b : unsigned) return std_logic is
  begin
    if a = b then
      return '1';
    end if;
    return '0';
  end function;
begin
  eq1 <= same(u(s), resize(unsigned'("11"), 4) + resize(unsigned'("01"), 4));
  eq2 <= same(unsigned(s), resize(unsigned'("11"), 4) + resize(unsigned'("01"), 4));
end architecture;
