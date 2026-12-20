-- A REAL process variable the netlist reads (#2313): read_uhdm has no real
-- type, so `r` was a 64-bit integer -- r + 0.5 added 0 and `r > 1.0`
-- compared with 1, and o stayed '0'.  nvc: o is '0', '0', then '1' from
-- the third clock edge (r = 1.5).  Refused.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_real_signal_refused is
  port (clk : in std_logic; o : out std_logic);
end entity;
architecture rtl of vhdl_real_signal_refused is
begin
  process (clk)
    variable r : real := 0.0;
  begin
    if rising_edge(clk) then
      r := r + 0.5;
      if r > 1.0 then o <= '1'; else o <= '0'; end if;
    end if;
  end process;
end architecture;
