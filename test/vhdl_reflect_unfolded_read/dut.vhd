-- A std.reflection mirror query Surelog cannot fold (#2248): `stm` holds a
-- different mirror in each arm of the `if`, so `stm.get_type_class`
-- depends on k at simulation time.  It read a silent constant; a mirror is
-- simulation-only state, and the design reads u: refused.
use std.reflection.all;

entity vhdl_reflect_unfolded_read is
  port (k : in bit; u : out boolean);
end entity;

architecture a of vhdl_reflect_unfolded_read is
  type m_t is array (1 to 2) of bit;
begin
  process (k)
    variable stm : subtype_mirror;
  begin
    if k = '1' then
      stm := boolean'reflect;
    else
      stm := m_t'reflect;
    end if;
    u <= stm.get_type_class = CLASS_ENUMERATION;
  end process;
end architecture;
