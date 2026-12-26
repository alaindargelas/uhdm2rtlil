-- A VHDL block's port map actual named like the block's own port (#2456):
-- the formal is the block's port, the actual the enclosing object of the
-- same name.  Only vpiActual tells them apart.
entity vhdl_block_port_map_scope is
  port (clk : in  bit;
        v   : in  bit_vector(1 downto 0);
        a   : in  bit;
        w   : out bit_vector(1 downto 0);
        y   : out bit;
        q   : out bit_vector(1 downto 0));
end entity;

architecture rtl of vhdl_block_port_map_scope is
  signal x : bit;
begin
  -- in port, bits swapped: w = v(0) & v(1)
  b2 : block
    port (v : in bit_vector(1 downto 0));
    port map (v(0) => v(1), v(1) => v(0));
  begin
    w <= v;
  end block;

  -- out port onto the same-named signal: x = not a
  b3 : block
    port (x : out bit);
    port map (x => x);
  begin
    x <= not a;
  end block;
  y <= x;

  -- bit selects of the block's port inside a clocked process
  b4 : block
    port (v : in bit_vector(1 downto 0));
    port map (v(1) => v(0), v(0) => a);
  begin
    process (clk) begin
      if rising_edge(clk) then
        q(0) <= v(1);
        q(1) <= v(0) xor v(1);
      end if;
    end process;
  end block;
end architecture;
