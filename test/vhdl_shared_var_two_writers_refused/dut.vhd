-- A shared variable of an architecture written by TWO clocked processes,
-- read whole (not as a memory): read_uhdm makes a variable the state of the
-- one process that writes it, so two writers were two drivers of one wire
-- -- with the initial value, flops fighting a constant driver, the flag
-- stuck at '0' (GhdlGna bug18810's live-value table).  Refused by name
-- (#2572).  A shared variable used as a memory with a write port per
-- process is supported: vhdl_shared_var_dpram.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_shared_var_two_writers_refused is
  port (clk_a, clk_b, set_a, set_b : in std_logic; q : out std_logic);
end entity;
architecture rtl of vhdl_shared_var_two_writers_refused is
  shared variable flag : std_logic := '0';
begin
  pa : process (clk_a) begin
    if rising_edge(clk_a) then
      if set_a = '1' then flag := '1'; end if;
    end if;
  end process;
  pb : process (clk_b) begin
    if rising_edge(clk_b) then
      if set_b = '1' then flag := '0'; end if;
    end if;
  end process;
  q <= flag;
end architecture;
