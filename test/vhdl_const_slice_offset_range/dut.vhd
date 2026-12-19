-- A slice of a std_logic_vector CONSTANT whose range does not end at 0
-- (#2274): `u(4 to 5)` of `std_logic_vector(4 to 7)` and `ud(7 downto 6)`
-- of `(7 downto 4)`.  The slice bounds were taken as bit offsets into the
-- 4-bit value, fell off the end and read X.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_const_slice_offset_range is
  port ( a : in std_logic_vector(2 downto 0);
         y1, y2 : out std_logic_vector(1 downto 0);
         y3 : out std_logic_vector(2 downto 0) );
end;
architecture rtl of vhdl_const_slice_offset_range is
  constant u : std_logic_vector(4 to 7) := "1011";
  constant ud : std_logic_vector(7 downto 4) := "1001";
begin
  y1 <= u(4 to 5) xor a(1 downto 0);      -- "10"
  y2 <= ud(7 downto 6) xor a(2 downto 1); -- "10"
  y3 <= u(5 to 7) xor a;                  -- "011"
end;
