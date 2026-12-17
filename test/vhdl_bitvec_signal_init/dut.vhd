-- An undriven bit_vector signal keeps its initial value (#2218): the
-- 2-state tie made it 0 before the initial value could be applied.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_bitvec_signal_init is
  port (a : in  bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0);         -- a xor s2
        z : out std_logic_vector(3 downto 0));  -- to_slv(a) xor s4
end entity;
architecture x of vhdl_bitvec_signal_init is
  signal s2 : bit_vector(3 downto 0) := "1100";
  signal s4 : std_logic_vector(3 downto 0) := "1010";
begin
  y <= a xor s2;
  z <= to_stdlogicvector(a) xor s4;
end architecture;
