-- An access object local to a process (#2248).  Surelog -synth keeps the
-- statement that writes the port from it; the allocator and the dereference
-- imported as EMPTY values, so z4 read the constant 0 with only warnings.
-- They are simulation-only state, and the design reads z4: refused.
package p is
  type int_ptr is access integer;
end package;

use work.p.all;

entity vhdl_access_alloc_output is
  port (a : in natural range 0 to 15; z4 : out natural);
end entity;

architecture rtl of vhdl_access_alloc_output is
begin
  process (a)
    variable r : int_ptr;
  begin
    r := new integer'(a);
    z4 <= r.all;
    deallocate(r);
  end process;
end architecture;
