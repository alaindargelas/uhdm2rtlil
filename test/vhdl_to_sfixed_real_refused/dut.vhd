-- Filter taps as to_sfixed of REAL literals (#2313, NvcRegress issue810):
-- read_uhdm read each real as an integer, so every tap was 0 and the
-- product below folded to 0.  It is refused instead.
library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;
entity vhdl_to_sfixed_real_refused is
  port (x : in sfixed(3 downto -4); y0, y1 : out sfixed(7 downto -8));
end entity;
architecture rtl of vhdl_to_sfixed_real_refused is
  type taps_t is array (0 to 1) of sfixed(3 downto -4);
  constant H : taps_t := (to_sfixed(-0.25, 3, -4), to_sfixed(1.5, 3, -4));
begin
  y0 <= x * H(0);
  y1 <= x * H(1);
end architecture;
