-- The implicit initial value of a signal of a range-constrained integer
-- subtype is its 'left (LRM 6.4.2.3, #2224): Surelog lowers the subtype to a
-- narrow vector whose vpiTypedefAlias is the int_typespec with the bounds.
-- Nothing drives c, d, e or r, so they keep it; they read undriven before.
entity vhdl_ranged_int_implicit_init is
  port (o1, o2, o3, o4 : out integer;
        check_1        : out boolean);
end entity;
architecture test of vhdl_ranged_int_implicit_init is
  subtype small is integer range -5 to 5;
  type rec is record
    a : integer range 3 to 9;
    b : small;
  end record;
  signal c : integer range 3 to 9;
  signal d : integer range 9 downto 3;
  signal e : small;
  signal r : rec;
begin
  o1 <= c;
  o2 <= d;
  o3 <= e;
  o4 <= r.a + r.b;
  check_1 <= c = 3 and d = 9 and e = -5 and r.a = 3 and r.b = -5;
end architecture;
