-- An instance of a component that no entity binds (a vendor primitive
-- whose library is not read: GhdlGna issue1926's ecp5pll instantiates
-- EHXPLLL, #2426) was dropped without a word, so the outputs it drives had
-- no driver.  Until it can be kept as a blackbox (Surelog #4839) every drop
-- is warned about by name, inside a generate as well, while the instance
-- that IS bound (u_sub) is read and warned about by no one.
entity vhdl_unbound_component_warned_sub is
  port (i : in bit; o : out bit);
end entity;
architecture rtl of vhdl_unbound_component_warned_sub is
begin
  o <= not i;
end architecture;

entity vhdl_unbound_component_warned is
  port (a : in bit_vector(1 downto 0); y : out bit_vector(1 downto 0);
        z : out bit; check_1 : out boolean);
end entity;
architecture rtl of vhdl_unbound_component_warned is
  component vendor_prim is
    port (i : in bit; o : out bit);
  end component;
begin
  u_sub : entity work.vhdl_unbound_component_warned_sub port map (i => a(0), o => z);
  gen : for k in 0 to 1 generate
    u_prim : vendor_prim port map (i => a(k), o => y(k));
  end generate;
  check_1 <= z = not a(0);
end architecture;
