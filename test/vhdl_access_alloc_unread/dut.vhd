-- An access object local to a process whose value nothing in the design
-- reads (#2248): `dbg` is testbench bookkeeping beside the real output.
-- The allocator is an X placeholder that reaches no sink, so the read
-- succeeds and z is computed as written.  The check follows each assignment
-- of the process separately: `z <= a + 1` does not depend on the allocator.
library ieee;
use ieee.numeric_std.all;

package p is
  type int_ptr is access integer;
end package;

library ieee;
use ieee.numeric_std.all;
use work.p.all;

entity vhdl_access_alloc_unread is
  port (a : in unsigned(3 downto 0); z : out unsigned(3 downto 0));
end entity;

architecture rtl of vhdl_access_alloc_unread is
  signal dbg : natural;
begin
  process (a)
    variable r : int_ptr;
  begin
    r := new integer'(to_integer(a));
    dbg <= r.all;
    deallocate(r);
    z <= a + 1;
  end process;
end architecture;
