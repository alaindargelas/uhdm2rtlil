-- Recursive entities: each level's generics differ from its parent's, so
-- each level is its own module ($paramod), not the top's.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A ones-count over W bits, split unevenly (popcount-like): the two
-- children get different generics, L = W - (W+1)/3 and (W+1)/3.
entity rcount is
  generic (W : positive := 7);
  port (d : in std_logic_vector(W-1 downto 0);
        n : out unsigned(3 downto 0));
end entity;
architecture a of rcount is
begin
  leaf : if W = 1 generate
    n <= "000" & d(0);
  else generate
    constant L : positive := W - (W + 1) / 3;
    signal nl, nh : unsigned(3 downto 0);
  begin
    lo : entity work.rcount generic map (W => L)
      port map (d => d(L-1 downto 0), n => nl);
    hi : entity work.rcount generic map (W => W - L)
      port map (d => d(W-1 downto L), n => nh);
    n <= nl + nh;
  end generate;
end architecture;

-- The top recurses too: an xor tree whose else-generate branch declares
-- the signal its children's port maps write.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_recursive_entity is
  generic (WIDTH : positive := 8);
  port (xi : in std_logic_vector(WIDTH-1 downto 0);
        xo : out std_logic;
        cnt : out unsigned(3 downto 0));
end entity;
architecture rtl of vhdl_recursive_entity is
begin
  g : if WIDTH = 2 generate
    xo <= xi(1) xor xi(0);
    cnt <= (others => '0');
  else generate
    signal xt : std_logic_vector(1 downto 0);
  begin
    s : for i in 0 to 1 generate
      u : entity work.vhdl_recursive_entity generic map (WIDTH => WIDTH / 2)
        port map (xi => xi((i+1)*WIDTH/2-1 downto i*WIDTH/2), xo => xt(i), cnt => open);
    end generate;
    xo <= xt(1) xor xt(0);
    c : entity work.rcount generic map (W => WIDTH - 1)
      port map (d => xi(WIDTH-2 downto 0), n => cnt);
  end generate;
end architecture;
