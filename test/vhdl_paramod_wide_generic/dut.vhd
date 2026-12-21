-- The $paramod name of an entity keeps an integer generic's 64 bits (#2336):
-- G => 2**36 and G => 2**37 named one module (32 zero bits), and the
-- second instance read the first's value.  nvc --std=2019: all TRUE.
entity wsub is
  generic (G : integer := 0);
  port (x : in integer range 0 to 2**40 - 1; s : out integer);
end entity;
architecture rtl of wsub is
begin
  s <= x + G;
end architecture;

entity vhdl_paramod_wide_generic is
  generic (G1 : integer := 2**37);
  port (x : in integer range 0 to 2**40 - 1 := 0; ok0, ok1, ok2, ok3 : out boolean);
end entity;
architecture rtl of vhdl_paramod_wide_generic is
  signal s0, s1, s2, s3 : integer;
begin
  u0 : entity work.wsub generic map (G => 2**36) port map (x => x, s => s0);
  u1 : entity work.wsub generic map (G => 2**37) port map (x => x, s => s1);
  u2 : entity work.wsub generic map (G => G1) port map (x => x, s => s2);
  u3 : entity work.wsub generic map (G => 5) port map (x => x, s => s3);
  ok0 <= s0 = x + 2**36;
  ok1 <= s1 = x + 2**37;
  ok2 <= s2 = x + 2**37;
  ok3 <= s3 = x + 5;
end architecture;
