-- A block port of a CONSTRAINED array type: read and proved, the passing
-- twin of vhdl_block_port_unconstrained_refused (#2373), so that refusal
-- cannot pass by refusing every block port.
entity vhdl_block_port_constrained is
  port (a0, a1 : in integer range 0 to 15; y0, y1 : out integer range 0 to 31);
end entity;
architecture rtl of vhdl_block_port_constrained is
begin
  b: block is
    port (pi : in integer_vector(1 to 2) := (0, 0); po : out integer_vector(1 to 2) := (0, 0));
    port map (pi => (a0, a1), po(1) => y0, po(2) => y1);
  begin
    po(1) <= pi(1) + pi(2);
    po(2) <= pi(2) + 3;
  end block;
end architecture;
