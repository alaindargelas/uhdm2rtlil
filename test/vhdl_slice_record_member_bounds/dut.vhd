-- A slice bounded by a member of a record OUTPUT port that is read back
-- (VHDL-2008), `m((idx.idx+1)*2 - 1 downto idx.idx*2)` (#2479, GhdlSynthCob
-- ram4): the bounds are a constant apart, a 2-bit window at idx.idx*2.  The
-- member had no structural key, so the window went unseen and the bounds
-- were folded as constants: idx.idx read 0 and the slice was m(1 downto 0).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package vhdl_slice_record_member_bounds_pkg is
  type rindx is record
    idx : natural;
  end record;
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_slice_record_member_bounds_pkg.all;
entity vhdl_slice_record_member_bounds is
  port (raddr : in std_logic_vector(1 downto 0);
        m     : in std_logic_vector(7 downto 0);
        rc    : out std_logic_vector(1 downto 0);
        idx   : out rindx);
end entity;

architecture behav of vhdl_slice_record_member_bounds is
begin
  rc <= m((idx.idx + 1) * 2 - 1 downto idx.idx * 2);
  idx.idx <= to_integer(unsigned(raddr));
end architecture;
