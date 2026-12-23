-- An instance of an unbound component inside a generate (#2426): Surelog
-- lists it on the enclosing module, with no elaborated instance, and the
-- reader dropped it.  The read must be refused, naming the instance, even
-- next to a BOUND instance of the same label at the top.
entity vhdl_unbound_component_in_generate_refused_sub is
  port (i : in bit; o : out bit);
end entity;
architecture rtl of vhdl_unbound_component_in_generate_refused_sub is
begin
  o <= not i;
end architecture;

entity vhdl_unbound_component_in_generate_refused is
  port (a : in bit_vector(1 downto 0); y : out bit_vector(1 downto 0); z : out bit);
end entity;
architecture rtl of vhdl_unbound_component_in_generate_refused is
  component vendor_prim is
    port (i : in bit; o : out bit);
  end component;
begin
  u_prim : entity work.vhdl_unbound_component_in_generate_refused_sub port map (i => a(0), o => z);
  outer : if true generate
    gen : for k in 0 to 1 generate
      u_prim : vendor_prim port map (i => a(k), o => y(k));
    end generate;
  end generate;
end architecture;
