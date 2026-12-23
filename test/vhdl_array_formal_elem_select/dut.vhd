-- An element, and a bit of an element, of a VHDL subprogram's formal of an
-- unconstrained array type (`dv(dv'high)(1)`: GhdlGna issue2 / issue317's
-- sortnet `kv(7)(0)`, `dv(63)(j)`), with an actual of either direction.
-- The actual keeps its LOWEST index at the LSB, so an element of a
-- DESCENDING actual is also found at k - low (`pick(v, 2)` read v(0)).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_array_formal_elem_select is
  port (a, b, c : in std_logic_vector(3 downto 0); o1, o2 : out std_logic_vector(3 downto 0);
        check_1, check_2, check_3 : out boolean);
end;
architecture t of vhdl_array_formal_elem_select is
  subtype T_DATA is std_logic_vector(3 downto 0);
  type T_DV is array (natural range <>) of T_DATA;
  function pick(dv : T_DV; k : natural) return T_DATA is
  begin
    return dv(k);
  end;
  function bit_of(dv : T_DV) return std_logic is
  begin
    return dv(dv'high)(1);
  end;
  function lo(dv : T_DV) return T_DATA is
  begin
    return dv(dv'low);
  end;
  signal v : T_DV(2 downto 0);
  signal u : T_DV(1 to 3);
begin
  v <= (a, b, c);   -- v(2)=a v(0)=c
  u <= (a, b, c);   -- u(1)=a u(3)=c
  o1 <= pick(v, 2);
  o2 <= pick(u, 3);
  check_1 <= pick(v, 2) = a and pick(v, 0) = c and pick(u, 1) = a and pick(u, 3) = c;
  check_2 <= bit_of(v) = a(1) and bit_of(u) = c(1);
  check_3 <= lo(v) = c and lo(u) = a;
end;
