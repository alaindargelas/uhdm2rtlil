-- An entity that instantiates itself with the SAME generics (no level
-- ends the recursion, as in GHDL issue123's carry-select ADDER, whose
-- configuration would pick another architecture): the read builds one
-- module holding a cell of its own type, and is refused by name.  A
-- recursion whose generics shrink per level is read (vhdl_recursive_entity).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_recursive_entity_refused is
  generic (N : positive := 4);
  port (x : in std_logic_vector(N - 1 downto 0); y : out std_logic);
end entity;
architecture rtl of vhdl_recursive_entity_refused is
  component vhdl_recursive_entity_refused is
    generic (N : positive);
    port (x : in std_logic_vector(N - 1 downto 0); y : out std_logic);
  end component;
  signal lo : std_logic;
begin
  g_split : if N > 1 generate
    u_lo : vhdl_recursive_entity_refused generic map (N => N)
      port map (x => x, y => lo);
    y <= lo xor x(0);
  end generate;
end architecture;
