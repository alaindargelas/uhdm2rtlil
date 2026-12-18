-- minimum / maximum of CHARACTER values (#2266).  Surelog lowers character
-- to a byte_typespec, which the reader took as a signed SystemVerilog byte:
-- character'val(238) sign-extended to a negative number and was taken as
-- smaller than 'm'.  A character is an enumeration: positions 0 to 255,
-- unsigned.  The ports are vectors so that the design can be co-simulated.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_char_minmax_unsigned is
  port ( e_i, f_i : in std_logic_vector(7 downto 0);
         lo, hi : out std_logic_vector(7 downto 0);
         lt : out boolean );
end entity;
architecture rtl of vhdl_char_minmax_unsigned is
  signal e, f : character;
begin
  e <= character'val(to_integer(unsigned(e_i)));
  f <= character'val(to_integer(unsigned(f_i)));
  lo <= std_logic_vector(to_unsigned(character'pos(minimum(e, f)), 8));
  hi <= std_logic_vector(to_unsigned(character'pos(maximum(e, 'm')), 8));
  lt <= e < f;
end architecture;
