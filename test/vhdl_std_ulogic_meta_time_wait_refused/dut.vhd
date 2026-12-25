-- A test bench process compares a value with no initial value with 'U'
-- (read_uhdm's 1-bit encoding cannot represent it) and then waits for a
-- time, writing an output the design reads.  Both are refused; the time
-- wait is the one reported, since no hardware can run it (NvcRegress
-- driver8, open1).  The metavalue refusal is kept until the design is
-- built, and raised only when nothing else refused it.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_time_wait_refused is
  port (o : out std_logic);
end entity;
architecture a of vhdl_std_ulogic_meta_time_wait_refused is
  signal x : std_logic;
begin
  p : process is
  begin
    assert x = 'U';
    x <= '1';
    wait for 1 ns;
    x <= '0';
    wait;
  end process;
  o <= x;
end architecture;
