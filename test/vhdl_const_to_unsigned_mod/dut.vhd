-- A VHDL constant initialised from `mod` over a generic (#2120):
-- `constant KU : unsigned(3 downto 0) := to_unsigned(K mod 16, 4)`.  The
-- VHDL `mod` was always a $modfloor CELL, so the constant was "not
-- constant" and defaulted to 0.  Values per the LRM (the sign of the
-- divisor): -4 mod 16 = 12, -5 mod 3 = 1, 20 mod 16 = 4.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity kmod is
  generic (K : integer);
  port (a : in unsigned(3 downto 0); y : out unsigned(3 downto 0));
end entity;

architecture rtl of kmod is
  constant KU : unsigned(3 downto 0) := to_unsigned(K mod 16, 4);
  constant K3 : unsigned(3 downto 0) := to_unsigned(K mod 3, 4);
begin
  y <= (a xor KU) + K3;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_const_to_unsigned_mod is
  port (a : in unsigned(3 downto 0);
        y0, y1, y2, y3 : out unsigned(3 downto 0));
end entity;

architecture rtl of vhdl_const_to_unsigned_mod is
begin
  u0 : entity work.kmod generic map (K => -4) port map (a, y0);
  u1 : entity work.kmod generic map (K => 3)  port map (a, y1);
  u2 : entity work.kmod generic map (K => 20) port map (a, y2);
  u3 : entity work.kmod generic map (K => -5) port map (a, y3);
end architecture;
