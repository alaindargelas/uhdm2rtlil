library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcdinc_gen1 is
  generic (ND : integer := 2);
  port (d : in std_logic_vector(2*(4*ND)-1 downto 0);
        ci : in std_logic_vector(1 downto 0);
        q : out std_logic_vector(2*(4*ND)-1 downto 0);
        co : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of bcdinc_gen1 is
  component bcdinc is
    generic (ND : integer := 2);
    port (d : in std_logic_vector(4*ND-1 downto 0);
          ci : in std_logic;
          q : out std_logic_vector(4*ND-1 downto 0);
          co : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : bcdinc
      generic map (ND => ND)
      port map (d => d(i*(4*ND)+(4*ND)-1 downto i*(4*ND)),
                ci => ci(i),
                q => q(i*(4*ND)+(4*ND)-1 downto i*(4*ND)),
                co => co(i));
  end generate;
end architecture;
