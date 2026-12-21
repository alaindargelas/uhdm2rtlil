-- VHDL `&` on a one-dimensional array of non-bit elements: the result's
-- elements are the left operand's (left to right) then the right
-- operand's.  An array value keeps its LEFT element at the low end, and
-- the concatenation was imported in SystemVerilog order, left operand at
-- the top: `s <= a & b` read (b, a), and a constant `x := a & b` mixed the
-- constant and signal layouts (GHDL VESTs tc2079 .. tc2093, the Cob
-- triage's user-array-concat group).
entity vhdl_array_concat_layout is
  port (p, q : in integer range 0 to 7;
        k    : in integer range 0 to 7;
        o_s, o_x, o_v : out integer range 0 to 7);
end entity;
architecture rtl of vhdl_array_concat_layout is
  type array_type is array (positive range <>) of integer;
  constant a : array_type(1 to 3) := (1, 2, 3);
  constant b : array_type(1 to 5) := (1, 2, 3, 4, 5);
  constant x : array_type := a & b;
  signal pq : array_type(1 to 2) := (others => 0);
  signal s  : array_type(1 to 5) := (others => 0);
  signal sv : array_type(1 to 5) := (others => 0);
begin
  pq <= (p, q);
  s <= pq & a;
  o_s <= s(k mod 5 + 1);
  o_x <= x(k + 1);
  process (all) is
    variable v : array_type(1 to 5);
  begin
    v := a & pq;
    sv <= v;
  end process;
  o_v <= sv(k mod 5 + 1);
end architecture;
