-- An allocator's value reaches the output through a process variable (#2248):
-- the simulation-only check follows the cone through v, so the read is refused.
package p is type int_ptr is access integer; end package;
use work.p.all;
entity vhdl_access_alloc_via_var is port (a : in natural range 0 to 15; z : out natural); end entity;
architecture rtl of vhdl_access_alloc_via_var is
begin
  process (a)
    variable r : int_ptr;
    variable v : integer;
  begin
    r := new integer'(a);
    v := r.all;
    z <= v;
    deallocate(r);
  end process;
end architecture;
