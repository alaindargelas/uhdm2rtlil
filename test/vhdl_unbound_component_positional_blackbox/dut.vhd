-- An instance of a component that no entity binds, with a positional port
-- map and no generics (#2426): kept as one cell of a blackbox module named
-- after the component, its inputs on a and b and its output driving c, as
-- GHDL's synthesis makes it a black box.  It was refused by name.
entity vhdl_unbound_component_positional_blackbox is
  port (a, b : in bit; c : out bit);
end entity;
architecture rtl of vhdl_unbound_component_positional_blackbox is
  component and_gate is
    port (a, b : in bit; c : out bit);
  end component;
begin
  u : and_gate port map (a, b, c);
end architecture;
