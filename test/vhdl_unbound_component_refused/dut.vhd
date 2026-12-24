-- A component with no entity (unbound) is dropped by Surelog's elaboration
-- (EL0500): the design read as an empty top, the instance gone.  It is
-- refused by name; GHDL's synthesis makes it a black box.
entity vhdl_unbound_component_refused is
  port (a, b : in bit; c : out bit);
end entity;
architecture rtl of vhdl_unbound_component_refused is
  component and_gate is
    port (a, b : in bit; c : out bit);
  end component;
begin
  u : and_gate port map (a, b, c);
end architecture;
