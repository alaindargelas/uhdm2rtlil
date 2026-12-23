-- std_logic_1164's `not` returns (1 to x'length): a select (3 downto 0) of
-- invert(i) is outside that range, an index error under nvc and ghdl -r.
-- It is refused rather than read as some other bits (#2376).  The legal
-- twin is test/vhdl_unconstrained_return.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_value_select_out_of_range_refused is
  port (i  : in  std_logic_vector(7 downto 0);
        o4 : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_value_select_out_of_range_refused is
  function invert(x : std_logic_vector) return std_logic_vector is
  begin
    return not x;
  end function;
begin
  o4 <= invert(i)(3 downto 0);
end architecture;
