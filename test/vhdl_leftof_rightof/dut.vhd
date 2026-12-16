-- T'leftof / T'rightof (#2144) were unsupported and read as 0.  For an
-- ascending type (every enumeration) they are 'pred / 'succ; for a
-- DESCENDING integer subtype, the other way round.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_leftof_rightof is
  port (sel : in  unsigned(1 downto 0);
        n   : in  unsigned(2 downto 0);
        y1, y2 : out unsigned(1 downto 0);    -- enum 'leftof / 'rightof
        z1, z2 : out unsigned(2 downto 0));   -- descending 'leftof / 'rightof
end entity;

architecture rtl of vhdl_leftof_rightof is
  type t is (A, B, C, D);
  subtype dn_t is integer range 7 downto 0;
  signal e : t;
  signal k : dn_t;
begin
  e <= t'val(to_integer(sel));
  k <= to_integer(n);
  y1 <= to_unsigned(t'pos(t'leftof(e)), 2) when e /= A else "11";
  y2 <= to_unsigned(t'pos(t'rightof(e)), 2) when e /= D else "00";
  z1 <= to_unsigned(dn_t'leftof(k), 3) when k /= 7 else "000";
  z2 <= to_unsigned(dn_t'rightof(k), 3) when k /= 0 else "111";
end architecture;
