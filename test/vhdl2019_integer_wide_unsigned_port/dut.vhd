-- A non-negative integer port wider than 32 bits (#2396): `integer range 0
-- to 2**40 - 1` is an unsigned 40-bit value, and an integer expression over
-- it read bit 39 as a sign (a + b was -2**39 + b for a = 2**39).
-- Surelog Vhdl2019Cob lrm/lrm_integer64.
entity vhdl2019_integer_wide_unsigned_port is
  port (a : in integer range 0 to 1099511627775;  -- 2**40 - 1
        b : in integer range -8 to 7;
        s : out integer;
        d : out integer;
        big : out boolean);
end entity;
architecture rtl of vhdl2019_integer_wide_unsigned_port is
begin
  s <= a + b;
  d <= b - a;
  big <= a + b >= 2**39;
end architecture;
