library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcdinc_dir1 is
  generic (ND : integer := 2);
  port (d : in std_logic_vector(4*ND-1 downto 0);
        ci : in std_logic;
        q : out std_logic_vector(4*ND-1 downto 0);
        co : out std_logic);
end entity;
architecture rtl of bcdinc_dir1 is
  component bcdinc_dir2 is
    generic (ND : integer := 2);
    port (d : in std_logic_vector(4*ND-1 downto 0);
          ci : in std_logic;
          q : out std_logic_vector(4*ND-1 downto 0);
          co : out std_logic);
  end component;
begin
  u0 : bcdinc_dir2
    generic map (ND => ND)
    port map (d => d,
              ci => ci,
              q => q,
              co => co);
end architecture;
