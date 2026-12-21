-- Surelog VhdlLiteralNames / VhdlOverloadElement checks read FALSE (#2386).
-- c1..c3: a STRING or bit_vector constant compared with an aggregate was
-- laid out as an ARRAY constant is (left element at the LSB), so the
-- comparison saw the aggregate reversed.  c4..c5: a function over an
-- unconstrained ARRAY formal measured the formal as one element, so
-- v(v'left) read 0; `variable res : m'element` was two bits.  c6: a TIME
-- literal was unsupported (X).  c7 and c8 are FALSE for real.
entity vhdl_const_agg_layout_elem is
  port (a : in bit_vector(7 downto 0);
        y : out bit_vector(7 downto 0));
end entity;
architecture rtl of vhdl_const_agg_layout_elem is
  type ivt is array (natural range <>) of integer;
  type mat is array (natural range <>) of bit_vector;
  function f (v : ivt) return integer is
  begin
    return v(v'left);
  end function;
  function first (m : mat) return bit_vector is
    variable res : m'element;
  begin
    res := m(m'left);
    return res;
  end function;
  constant q2 : string := """ ";
  constant b3 : bit_vector(0 to 2) := "100";
  constant b2 : bit_vector(1 downto 0) := "10";
  constant iv : ivt(0 to 1) := (5, 7);
  constant m1 : mat(0 to 1)(7 downto 0) := (x"80", x"10");
  signal t : time := 3 us;
  signal c1 : boolean := q2 = ('"', ' ');
  signal c2 : boolean := b3 = ('1', '0', '0');
  signal c3 : boolean := b2 = ('1', '0');
  signal c4 : boolean := f(iv) = 5;
  signal c5 : boolean := first(m1) = x"80";
  signal c7 : boolean := q2 = (' ', '"');
  signal c8 : boolean := f(iv) = 7;
begin
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
  y(4) <= a(4) when c5 else not a(4);
  y(5) <= a(5) when t = 3000 ns else not a(5);
  y(6) <= not a(6) when c7 else a(6);
  y(7) <= not a(7) when c8 else a(7);
end architecture;
