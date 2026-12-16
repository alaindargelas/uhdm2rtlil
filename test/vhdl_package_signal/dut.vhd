-- A signal declared in a PACKAGE, used by one design unit: it behaves as a
-- signal of that unit's architecture, also as an actual of a child
-- instance and as an array of a non-bit element type.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package vhdl_package_signal_pkg is
  type nib_vector is array (natural range <>) of unsigned(3 downto 0);
  signal pxor : unsigned(3 downto 0);
  signal parr : nib_vector(0 to 1);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_package_signal_add is
  port (x, y : in unsigned(3 downto 0); s : out unsigned(3 downto 0));
end entity;
architecture rtl of vhdl_package_signal_add is
begin
  s <= x + y;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_package_signal_pkg.all;
entity vhdl_package_signal is
  port (a, b : in unsigned(3 downto 0);
        y, z : out unsigned(3 downto 0));
end entity;
architecture rtl of vhdl_package_signal is
begin
  pxor <= a xor b;
  parr(0) <= a;
  u_add : entity work.vhdl_package_signal_add port map (x => parr(0), y => pxor, s => parr(1));
  y <= parr(1);
  z <= pxor;
end architecture;
