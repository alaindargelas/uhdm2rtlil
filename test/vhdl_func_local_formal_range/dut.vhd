-- A function local sized by a formal (`r : unsigned(w - 1 downto 0)`,
-- #2491): w is the call's actual, not a signal of the entity.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_func_local_formal_range is
  port (d  : in  std_logic_vector(7 downto 0);
        o4 : out unsigned(3 downto 0);
        o3 : out unsigned(2 downto 0));
end entity;

architecture rtl of vhdl_func_local_formal_range is
  function low_bits(x : std_logic_vector; w : positive) return unsigned is
    variable r : unsigned(w - 1 downto 0);
  begin
    for k in 0 to w - 1 loop
      r(k) := x(k);
    end loop;
    return r;
  end function;
begin
  o4 <= low_bits(d, 4);
  o3 <= low_bits(d, 3);
end architecture;
