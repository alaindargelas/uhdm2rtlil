-- A recursive entity (it instantiates itself under a generate, one level
-- per generic value) is refused by name: its generics are not derived per
-- level, so the read built one module holding a cell of its own type.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_recursive_entity_refused is
  generic (N : positive := 4);
  port (x : in std_logic_vector(N - 1 downto 0); y : out std_logic);
end entity;
architecture rtl of vhdl_recursive_entity_refused is
  signal lo, hi : std_logic;
begin
  g_leaf : if N = 1 generate
    y <= x(0);
  end generate;
  g_split : if N > 1 generate
    u_lo : entity work.vhdl_recursive_entity_refused generic map (N => N / 2)
      port map (x => x(N / 2 - 1 downto 0), y => lo);
    u_hi : entity work.vhdl_recursive_entity_refused generic map (N => N - N / 2)
      port map (x => x(N - 1 downto N / 2), y => hi);
    y <= lo xor hi;
  end generate;
end architecture;
