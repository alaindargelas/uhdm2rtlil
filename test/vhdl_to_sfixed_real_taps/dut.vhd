-- Filter taps as to_sfixed of REAL literals (NvcRegress issue810's shape):
-- each tap is computed exactly, as fixed_pkg's to_sfixed computes it
-- (#2321).  Read as integers every tap was 0 and the products folded to 0;
-- then it was refused (#2313).
library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;
entity vhdl_to_sfixed_real_taps is
  port (x : in sfixed(3 downto -4); y0, y1 : out sfixed(7 downto -8));
end entity;
architecture rtl of vhdl_to_sfixed_real_taps is
  type taps_t is array (0 to 1) of sfixed(3 downto -4);
  constant H : taps_t := (to_sfixed(-0.25, 3, -4), to_sfixed(1.5, 3, -4));
begin
  y0 <= x * H(0);
  y1 <= x * H(1);
end architecture;
