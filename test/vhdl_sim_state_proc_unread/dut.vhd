-- #2222: the twin of vhdl_sim_state_proc_shared_read.  The procedure over
-- a shared protected variable writes only a signal nothing reads (testbench
-- bookkeeping, like VUnit's `runner`), so it is skipped and the read
-- passes; the rest of the process is kept.
package p is
  type store_t is protected
    impure function next_id return natural;
  end protected;
  procedure take(signal s : out natural; n : natural);
end package;

package body p is
  type store_t is protected body
    variable cnt : natural := 0;
    impure function next_id return natural is
    begin
      cnt := cnt + 1;
      return cnt;
    end function;
  end protected body;

  shared variable store : store_t;

  procedure take(signal s : out natural; n : natural) is
  begin
    s <= n + store.next_id;
  end procedure;
end package body;

use work.p.all;
entity vhdl_sim_state_proc_unread is
  port (a : in natural range 0 to 15;
        z : out natural range 0 to 31);
end entity;

architecture rtl of vhdl_sim_state_proc_unread is
  signal ids : natural;
begin
  process (a)
  begin
    take(ids, a);
    z <= a + 1;
  end process;
end architecture;
