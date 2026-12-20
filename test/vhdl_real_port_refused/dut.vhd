-- A REAL-typed signal connected to an instance (#2313, GhdlVests tc417):
-- read_uhdm has no real type, so the signal was a 64-bit integer wire and
-- 2.75 arrived as an integer.  nvc: y = 1 (2.75 > 2.5).  Refused.
entity vhdl_real_port_refused_cmp is
  port (r : in real; y : out bit);
end entity;
architecture rtl of vhdl_real_port_refused_cmp is
begin
  y <= '1' when r > 2.5 else '0';
end architecture;

entity vhdl_real_port_refused is
  port (y : out bit);
end entity;
architecture rtl of vhdl_real_port_refused is
  signal r : real := 2.75;
begin
  u : entity work.vhdl_real_port_refused_cmp port map (r => r, y => y);
end architecture;
