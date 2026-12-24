-- Two BOUND instances that also carry a component actual in the model, the
-- shapes that #2426's first blackbox test mistook for unbound ones
-- (Vhdl2019Cob lcs2016_59, MixedLangCob sv_top_vhdl_lib_map): a component
-- bound to the work entity of its name by default binding, with a generic
-- map, and an entity of the mapped library mylib with a generic map, both
-- inside an entity that is itself instantiated (the trap showed only below
-- the top: cob_dut.u1, u.u).  Each stays a cell of its entity; nothing
-- becomes a blackbox.
entity c1 is
  generic (G : natural := 0);
  port (a, b : in bit; y : out bit);
end entity;
architecture rtl of c1 is
begin
  y <= (a xor b) when G = 3 else (a and b);
end architecture;

library mylib;
entity vhdl_bound_instance_not_blackbox_mid is
  port (a, b : in bit; y0, y1 : out bit);
end entity;
architecture rtl of vhdl_bound_instance_not_blackbox_mid is
  component c1 is
    generic (G : natural := 0);
    port (a, b : in bit; y : out bit);
  end component;
  signal s0, s1 : bit;
begin
  u0 : c1 generic map (G => 3) port map (a => a, b => b, y => s0);
  u1 : entity mylib.d generic map (K => 2) port map (a => a, b => b, y => s1);
  y0 <= s0;
  y1 <= s1;
end architecture;

entity vhdl_bound_instance_not_blackbox is
  port (a, b : in bit; y0, y1 : out bit; check_1, check_2 : out boolean);
end entity;
architecture rtl of vhdl_bound_instance_not_blackbox is
  signal s0, s1 : bit;
begin
  m : entity work.vhdl_bound_instance_not_blackbox_mid port map (a => a, b => b, y0 => s0, y1 => s1);
  y0 <= s0;
  y1 <= s1;
  check_1 <= s0 = (a xor b);
  check_2 <= s1 = (a or b);
end architecture;
