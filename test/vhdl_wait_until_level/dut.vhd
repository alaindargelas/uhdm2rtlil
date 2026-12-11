-- `wait until clk = '1'` waits for an event on clk and then finds it '1': a
-- rising edge in simulation (IEEE 1076.6 accepts it for synthesis too).
-- GHDL's synthesis infers a latch for it, so there is no GHDL reference:
-- the check is structural (#2020).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_wait_until_level is
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of vhdl_wait_until_level is
begin
  process
  begin
    wait until clk = '1';
    q <= d;
  end process;
end architecture;
