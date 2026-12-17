-- An enumeration variable re-assigned from an attribute of ITSELF
-- (`l := t'pred(l)`, `m := t'val(t'pos(m) / 2)`): the attribute reads the
-- variable's current value, not its final one (#2145).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_enum_attr_self is
  port (sel : in unsigned(1 downto 0); c : in std_logic;
        y, z : out unsigned(1 downto 0));
end entity;

architecture rtl of vhdl_enum_attr_self is
  type t is (A, B, C0, D);
begin
  process (all)
    variable l, m : t;
  begin
    l := t'val(to_integer(sel));
    if c = '1' and l /= A then
      l := t'pred(l);
    elsif c = '0' and l /= D then
      l := t'succ(l);
    end if;
    m := t'val(to_integer(sel));
    m := t'val(t'pos(m) / 2 + 1);
    y <= to_unsigned(t'pos(l), 2);
    z <= to_unsigned(t'pos(m), 2);
  end process;
end architecture;
