-- An allocator's value reaches the output only through a branch CONDITION
-- (#2248): a control dependence is still a read, so the read is refused.
package p is type int_ptr is access integer; end package;
use work.p.all;
entity vhdl_access_alloc_via_branch is port (a : in natural range 0 to 15; z : out bit); end entity;
architecture rtl of vhdl_access_alloc_via_branch is
begin
  process (a)
    variable r : int_ptr;
    variable v : integer;
  begin
    r := new integer'(a);
    v := r.all;
    if v > 0 then z <= '1'; else z <= '0'; end if;
    deallocate(r);
  end process;
end architecture;
