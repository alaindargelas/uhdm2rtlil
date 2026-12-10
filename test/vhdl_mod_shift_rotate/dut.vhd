library ieee;
use ieee.numeric_std.all;

-- mod (the sign of the divisor), sla / sra (fill with the rightmost /
-- leftmost bit) and rol / ror by a count that may exceed the width.
-- GHDL's synthesis rejects a variable sla / sra and gets mod wrong for
-- many negative operands, so test_structural.ys proves values taken from
-- its SIMULATOR (ghdl -r).
entity vhdl_mod_shift_rotate is
  port (
    a, b  : in  signed(7 downto 0);
    x     : in  bit_vector(7 downto 0);
    n     : in  natural range 0 to 15;
    o_mod : out signed(7 downto 0);
    o_sla : out bit_vector(7 downto 0);
    o_sra : out bit_vector(7 downto 0);
    o_rol : out bit_vector(7 downto 0);
    o_ror : out bit_vector(7 downto 0));
end vhdl_mod_shift_rotate;

architecture rtl of vhdl_mod_shift_rotate is
begin
  o_mod <= a mod b;
  o_sla <= x sla n;
  o_sra <= x sra n;
  o_rol <= x rol n;
  o_ror <= x ror n;
end rtl;
