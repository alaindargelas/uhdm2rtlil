-- Two concurrent assignments to slices of a resolved signal whose bounds
-- are not static (they read the input n).  Each driver is the WHOLE
-- signal, the LRM's longest static prefix: the bits an assignment does not
-- reach keep r's initial "0000" in its driver, and resolve with the other
-- driver's values (nvc 1.23.1: d = "1011", n = 1 gives o = "XX0X", not the
-- rotation "1101").  Refused, as on main (#2211): the bit-by-bit
-- resolution only takes targets with static selects.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_resolved_nonstatic_slice_refused is
  port (d : in  std_logic_vector(3 downto 0);
        n : in  std_logic_vector(1 downto 0);
        o : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_resolved_nonstatic_slice_refused is
  signal r : std_logic_vector(3 downto 0) := "0000";
begin
  r(3 downto 4 - to_integer(unsigned(n))) <= d(to_integer(unsigned(n)) - 1 downto 0);
  r(3 - to_integer(unsigned(n)) downto 0) <= d(3 downto to_integer(unsigned(n)));
  o <= r;
end architecture;
