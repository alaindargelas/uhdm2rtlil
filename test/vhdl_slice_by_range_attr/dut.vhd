-- A slice whose range is another object's range attribute: `v(o'range)`
-- and `w(o'reverse_range)` (GhdlSynth issue2177 vlm5030_gl's
-- `o_dao <= std_logic_vector(dacpwm(o_dao'range))`).  Surelog hands it over
-- as a bit select indexed by the attribute; read_uhdm imported the index
-- EMPTY and dropped the whole read, so the output was constant 0 (#2027).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_slice_by_range_attr is
  port (ndac : in  std_logic_vector(4 downto 0);
        sel  : in  std_logic;
        a    : in  std_logic_vector(0 to 7);
        o_dao : out std_logic_vector(5 downto 0);
        o_mid : out std_logic_vector(5 downto 2);
        o_asc : out std_logic_vector(2 to 5));
end;
architecture rtl of vhdl_slice_by_range_attr is
  signal dacval, dacpwm : signed(o_dao'high + 1 downto 0);
  signal wide : std_logic_vector(9 downto 0);
begin
  dacval <= resize(signed(not ndac), dacval'length) + 16 + 1;
  dacpwm <= dacval when sel = '1' else dacval + 1;
  -- the low bits of a wider vector, through the output's own range
  o_dao <= std_logic_vector(dacpwm(o_dao'range));
  -- a middle slice of a vector with a different range
  wide <= ndac & not ndac;
  o_mid <= wide(o_mid'range);
  -- an ascending vector sliced through a descending object's reverse range
  o_asc <= a(o_mid'reverse_range);
end;
