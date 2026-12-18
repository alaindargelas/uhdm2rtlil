-- Arithmetic over narrow INTEGER subtypes is INTEGER arithmetic (#2265, LRM
-- 5.2.3: a subtype's operators are its base type's).  A `natural range 0 to
-- 15` value is a 4-bit unsigned and an `integer range -128 to 127` one an
-- 8-bit signed; the operators were built at those widths: abs(-128) gave
-- -128, a difference of naturals was unsigned, and a - b of a 4-bit signed
-- and a 4-bit natural added the signed one as unsigned.
entity vhdl_integer_subtype_arith_sub is
  port ( a : in integer range -8 to 7;
         b : in natural range 0 to 15;
         s : out integer range -16 to 23;
         d : out integer range -23 to 7 );
end entity;
architecture rtl of vhdl_integer_subtype_arith_sub is
  constant K : integer := 1;
begin
  s <= a + b + K;
  d <= a - b;
end architecture;

entity vhdl_integer_subtype_arith is
  port ( a, b : in natural range 0 to 15;
         s : in integer range -128 to 127;
         sa : in integer range -8 to 7;
         ab : out integer range 0 to 128;
         df : out integer range -15 to 15;
         lt : out boolean;
         ss : out integer range -16 to 23;
         sd : out integer range -23 to 7 );
end entity;
architecture rtl of vhdl_integer_subtype_arith is
begin
  ab <= abs(s);
  df <= a - b;
  lt <= (a - b) < s;
  u : entity work.vhdl_integer_subtype_arith_sub port map (a => sa, b => b, s => ss, d => sd);
end architecture;
