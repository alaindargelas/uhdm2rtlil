-- Two concurrent drivers of an overlapping slice of a resolved
-- std_logic_vector (GhdlSynth issue1428/repro6).  s(5 downto 4) has two
-- drivers: b(5 downto 4) and "00".  nvc 1.23.1: for b = x"30", s(5) is
-- 'X', and a = '1' ('X' /= '0').  Main kept one driver: s(5 downto 4) read
-- "00" and a read '0'.  The two drivers are resolved bit by bit, and the
-- 'X' s(5) can take reaches the comparison, which reads 'X' as an
-- ordinary value: refused (#2211).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_slice_overlap_refused is
  port (b : in std_logic_vector(7 downto 0); a : out std_logic);
end;
architecture a of vhdl_resolved_slice_overlap_refused is
  signal s : std_logic_vector(7 downto 0);
begin
  s(5 downto 0) <= b(5 downto 0);
  a <= '1' when s /= x"00" else '0';
  s(7 downto 4) <= "0000";
end;
