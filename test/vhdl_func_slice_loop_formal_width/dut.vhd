-- A function result filled by a loop of slice writes, the local's range
-- and the slices given by the formals (#2482).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_func_slice_loop_formal_width is
  port (a  : in  std_logic_vector(0 downto 0);
        a2 : in  std_logic_vector(1 downto 0);
        b1 : out std_logic_vector(3 downto 0);
        b4 : out std_logic_vector(3 downto 0);
        b5 : out std_logic_vector(5 downto 0));
end entity;

architecture rtl of vhdl_func_slice_loop_formal_width is
  function rep(x : unsigned; n : natural) return unsigned is
    variable r : unsigned(n * x'length - 1 downto 0);
  begin
    for i in 0 to n - 1 loop
      r((i + 1) * x'length - 1 downto i * x'length) := x;
    end loop;
    return r;
  end function;
begin
  b1 <= std_logic_vector(rep(unsigned(a), 4));
  b4 <= std_logic_vector(rep(unsigned(a2), 2));
  b5 <= std_logic_vector(rep(unsigned(a2), 3));
end architecture;
