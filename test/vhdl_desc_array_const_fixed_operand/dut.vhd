-- A constant of a DESCENDING array of one-bit elements keeps its left
-- element at the MSB end, as a signal of that type does: `hq <= H0` with H0
-- an sfixed(3 downto -4) constant came out bit-reversed.  And a fixed-point
-- CONSTANT (or an element of an array of sfixed) is a signed fixed-point
-- operand: x * H0 multiplied unsigned (found with #2321's to_sfixed taps).
library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;
entity vhdl_desc_array_const_fixed_operand is
  port (x : in sfixed(3 downto -4);
        hq : out sfixed(3 downto -4);
        p0, p1 : out sfixed(7 downto -8));
end entity;
architecture rtl of vhdl_desc_array_const_fixed_operand is
  constant H0 : sfixed(3 downto -4) := "11111100";   -- -0.25
  type taps_t is array (0 to 1) of sfixed(3 downto -4);
  constant H : taps_t := ("11111100", "00011000");   -- -0.25, 1.5
begin
  hq <= H0;
  p0 <= x * H0;
  p1 <= x * H(1);
end architecture;
