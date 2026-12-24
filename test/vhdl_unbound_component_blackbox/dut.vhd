-- An instance of a component that no entity binds, with a generic map
-- (#2426, the shape of GhdlGna issue1926 ecp5pll's EHXPLLL): it is kept as a
-- cell of a blackbox module named after the component, with the component's
-- ports and the static generic value, and a warning naming it.  u2's
-- generic is a function call, which the model gives no value (Surelog: no
-- param_assign, as for ecp5pll's CLKI_DIV => params.refclk_div): the
-- warning names it as left out.
entity vhdl_unbound_component_blackbox is port (a : in bit; y, y2 : out bit); end;
architecture rtl of vhdl_unbound_component_blackbox is
  function f(n : natural) return natural is begin return n + 1; end function;
  component BOX generic (G : integer := 0); port (i : in bit; o : out bit); end component;
begin
  u: BOX generic map (G => 3) port map (i => a, o => y);
  u2: BOX generic map (G => f(3)) port map (i => a, o => y2);
end;
