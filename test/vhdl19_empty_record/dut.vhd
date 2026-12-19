-- A record type with no elements has no bits (#2194, VHDL-2019).
entity vhdl19_empty_record is
  port ( a : in bit; o, o2 : out bit; c1, c2, c3, c4 : out boolean );
end entity;
architecture x of vhdl19_empty_record is
  type r4 is record
  end record;
  type rr is record e : r4; b : bit; end record;
  signal s4, s4b : r4;
  signal q, q2 : rr;
  function same(x, y : r4) return boolean is begin return x = y; end function;
begin
  o <= a;
  s4 <= s4b;
  q.b <= a; q2 <= q;
  o2 <= q2.b;
  c1 <= s4 = s4b;
  c2 <= not (s4 /= s4b);
  c3 <= q.e = q2.e;
  c4 <= same(s4, s4b);
end architecture;
