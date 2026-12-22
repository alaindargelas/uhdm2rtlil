-- An ELEMENT of an unconstrained-array formal (#2402): `m(m'left)'length`
-- and a local `variable res : m'element` (Surelog gives it the range
-- `m(m'left)'left to m(m'left)'right`) took m's OWN range, 2 elements,
-- instead of the element's 8 or 4 bits -- inlined with a signal actual
-- (first(s1) was one bit) and folded with a constant one (elen(c1) = 2).
-- GhdlGna issue2136/repro1 and issue3204/tb.
entity vhdl_array_formal_elem_attr is
  port (a : in bit_vector(7 downto 0);
        b : in bit_vector(3 downto 0);
        y : out bit_vector(7 downto 0);
        z : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_array_formal_elem_attr is
  type mat is array (natural range <>) of bit_vector;
  function first (m : mat) return bit_vector is
    variable res : m'element;
  begin
    res := m(m'left);
    return res;
  end;
  function elen (m : mat) return natural is
  begin
    return m(m'left)'length;
  end;
  function eleft (m : mat) return natural is
    variable c : m'element;
  begin
    c := (others => '0');
    return c'left;
  end;
  signal s1 : mat(0 to 1)(7 downto 0);
  constant c1 : mat(1 to 2)(3 downto 0) := (x"5", x"a");
begin
  s1(0) <= a;
  s1(1) <= not a;
  y <= first(s1);
  z <= b when elen(c1) = 4 and eleft(c1) = 3 and elen(s1) = 8 else not b;
end architecture;
