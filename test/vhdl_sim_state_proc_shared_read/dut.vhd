-- #2222: a procedure over simulation-only state (a method of a package's
-- shared protected variable) is skipped, like TEXTIO.  Here its signal
-- formal drives the port z, so skipping it would drop logic the design
-- uses: the read must fail, naming z.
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
entity vhdl_sim_state_proc_shared_read is
  port (a : in natural range 0 to 15;
        z : out natural);
end entity;

architecture rtl of vhdl_sim_state_proc_shared_read is
begin
  process (a)
  begin
    take(z, a);
  end process;
end architecture;
