-- std_logic_1164's strength strippers To_X01 / To_X01Z / To_UX01 are the
-- identity in two-state hardware (GHDL synthesizes them as wires).  Inlined,
-- their bodies read the cvt_to_x01* tables and the read failed or gave X
-- (GhdlSynth issue2285; #2027).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_to_x01_passthrough is
  port (a, b, c : in  std_logic;
        v       : in  std_logic_vector(3 downto 0);
        x, y    : out std_logic;
        w       : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_to_x01_passthrough is
begin
  x <= To_X01(a) and To_X01Z(b);
  y <= To_UX01(c) xor a;
  w <= To_X01(v);
end architecture;
