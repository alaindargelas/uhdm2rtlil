-- A TOP entity with an empty architecture is an empty design, not a black
-- box: VHDL has no "empty module = cell stub" convention (read_verilog's).
-- The second top below, which nothing instantiates, was marked
-- (* blackbox *), so a design whose top has an empty architecture read as
-- no design at all.  An empty entity a cell instantiates stays a stub.
entity vhdl_empty_architecture_sink is
  port (d : in bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_empty_architecture_sink is
begin
end architecture;

entity vhdl_empty_architecture_kept is
  port (x : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_empty_architecture_kept is
begin
  y <= not x;
end architecture;
