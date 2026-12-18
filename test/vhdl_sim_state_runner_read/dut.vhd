-- #2253, the refusing twin of vhdl_sim_state_runner_unread: the runner
-- written by the skipped setup procedure reaches the port busy through a
-- signal and a design process, so skipping setup would drop logic the
-- design uses.  The read must fail, naming runner.
package runner_pkg is
  type store_t is protected
    impure function next_id return natural;
  end protected;
  procedure setup(signal r : out natural);
  procedure watchdog(signal r : in natural; n : natural);
  function more(signal r : natural) return boolean;
  procedure cleanup(signal r : in natural);
end package;

package body runner_pkg is
  type store_t is protected body
    variable cnt : natural := 0;
    impure function next_id return natural is
    begin
      cnt := cnt + 1;
      return cnt;
    end function;
  end protected body;

  shared variable store : store_t;

  procedure setup(signal r : out natural) is
  begin
    r <= store.next_id;
  end procedure;

  procedure watchdog(signal r : in natural; n : natural) is
  begin
    assert r <= n + store.next_id report "watchdog timeout" severity note;
  end procedure;

  function more(signal r : natural) return boolean is
  begin
    return r < 3;
  end function;

  procedure cleanup(signal r : in natural) is
  begin
    report "cleanup " & integer'image(r + store.next_id);
  end procedure;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use work.runner_pkg.all;

entity vhdl_sim_state_runner_read is
  port (clk : in std_logic;
        i   : in std_logic_vector(7 downto 0);
        o   : out std_logic_vector(7 downto 0);
        busy : out std_logic);
end entity;

architecture rtl of vhdl_sim_state_runner_read is
  signal runner : natural := 0;
  signal r2 : natural;
begin
  setup(runner);
  watchdog(runner, 10);

  process
  begin
    for k in 0 to 2 loop
      exit when not more(runner);
    end loop;
    assert runner < 100 report "runner out of range" severity note;
    report "runner = " & integer'image(runner);
    cleanup(runner);
    wait;
  end process;

  -- runner reaches the port busy through a signal and a process
  r2 <= runner + 1;
  process (r2)
  begin
    if r2 > 1 then busy <= '1'; else busy <= '0'; end if;
  end process;

  -- the design: a one-stage delay line
  process (clk)
  begin
    if rising_edge(clk) then
      o <= i;
    end if;
  end process;
end architecture;
