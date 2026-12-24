-- An instance of a component that no entity binds, with a generic map
-- (#2426, the shape of GhdlGna issue1926 ecp5pll's EHXPLLL): it is kept as a
-- cell of a blackbox module named after the component, with the component's
-- ports and the static generic value, and a warning naming it.
entity vhdl_unbound_component_blackbox is port (a : in bit; y : out bit); end;
architecture rtl of vhdl_unbound_component_blackbox is
  component BOX generic (G : integer := 0); port (i : in bit; o : out bit); end component;
begin
  u: BOX generic map (G => 3) port map (i => a, o => y);
end;
