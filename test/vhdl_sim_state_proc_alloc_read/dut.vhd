-- #2222: a procedure over simulation-only state (an allocator) is skipped,
-- like TEXTIO.  Here its signal formal drives the port z, so skipping it
-- would drop logic the design uses: the read must fail, naming z.
package p is
  type int_ptr is access integer;
  procedure take(signal s : out natural; n : natural);
end package;

package body p is
  procedure take(signal s : out natural; n : natural) is
    variable q : int_ptr;
  begin
    q := new integer'(n);
    s <= q.all;
    deallocate(q);
  end procedure;
end package body;

use work.p.all;
entity vhdl_sim_state_proc_alloc_read is
  port (a : in natural range 0 to 15;
        z : out natural range 0 to 31);
end entity;

architecture rtl of vhdl_sim_state_proc_alloc_read is
begin
  process (a)
  begin
    take(z, a);
  end process;
end architecture;
