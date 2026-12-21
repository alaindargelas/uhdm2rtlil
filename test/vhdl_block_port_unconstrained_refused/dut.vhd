-- A block port of an UNCONSTRAINED array type (an array of integers) takes its range from the
-- port map (#2373).  The reader skipped it and dropped the block's logic;
-- until it is supported the read is refused.  Twin:
-- vhdl_block_port_constrained.
entity vhdl_block_port_unconstrained_refused is
  port (a0, a1 : in integer range 0 to 15; y0, y1 : out integer range 0 to 31);
end entity;
architecture rtl of vhdl_block_port_unconstrained_refused is
begin
  b: block is
    port (pi : in integer_vector; po : out integer_vector);
    port map (pi => (a0, a1), po(1) => y0, po(2) => y1);
  begin
    po(1) <= pi(1) + pi(2);
    po(2) <= pi(2) + 3;
  end block;
end architecture;
