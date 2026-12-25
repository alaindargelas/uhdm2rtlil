-- Two drivers of a resolved bit that can disagree ('X'), and the bit is
-- compared: VHDL's predefined /= reads "0000000X" /= x"00" as TRUE (nvc
-- 1.23.1: a = '1' for b = x"01"), where the netlist's x is unknown.
-- Refused by name.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_resolved_x_compare_refused is
  port (a : out std_logic;
        b : in  std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl_resolved_x_compare_refused is
  signal s : std_logic_vector(7 downto 0);
begin
  s <= b;
  s(0) <= '0';
  a <= '1' when s /= x"00" else '0';
end architecture;
