-- Slice writes to an ascending function-local vector (#2203).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_local_asc_slice_write is
  port (a : in std_logic_vector(1 to 2);
        b : in std_logic_vector(3 downto 0);
        y3 : out std_logic_vector(1 to 3);
        y4 : out std_logic_vector(0 to 5);
        y5 : out std_logic_vector(7 downto 0);
        y6 : out std_logic_vector(1 to 3));
end entity;
architecture x of vhdl_func_local_asc_slice_write is
  -- the issue's shape: an ascending local written through a descending alias
  function f(x : std_logic_vector) return std_logic_vector is
    variable rv : std_logic_vector(1 to 3) := (others => '0');
    alias ra : std_logic_vector(2 downto 0) is rv;
  begin
    ra(2 downto 2) := (others => '0');
    ra(1 downto 0) := x;
    return rv;
  end function;
  -- the same with a bound from an alias of the formal
  function f2(x : std_logic_vector) return std_logic_vector is
    alias xa : std_logic_vector(x'length - 1 downto 0) is x;
    variable rv : std_logic_vector(1 to 3) := (others => '0');
    alias ra : std_logic_vector(2 downto 0) is rv;
  begin
    ra(2 downto 2) := (others => '0');
    ra(xa'left downto 0) := x;
    return rv;
  end function;
  -- ascending slices written directly
  function g(x : std_logic_vector(3 downto 0)) return std_logic_vector is
    variable rv : std_logic_vector(0 to 5) := (others => '1');
  begin
    rv(1 to 2) := x(3 downto 2);
    rv(4 to 5) := x(1 downto 0);
    return rv;
  end function;
  -- a descending local, unchanged
  function h(x : std_logic_vector(3 downto 0)) return std_logic_vector is
    variable rv : std_logic_vector(7 downto 0) := (others => '0');
  begin
    rv(6 downto 3) := x;
    return rv;
  end function;
begin
  y3 <= f(a);
  y4 <= g(b);
  y5 <= h(b);
  y6 <= f2(a);
end architecture;
