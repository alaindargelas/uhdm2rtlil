library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_bcdinc_dir is
  port (d : in std_logic_vector(11 downto 0);
        ci : in std_logic;
        q : out std_logic_vector(11 downto 0);
        co : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_bcdinc_dir is
  component bcdinc is
    generic (ND : integer := 2);
    port (d : in std_logic_vector(4*ND-1 downto 0);
          ci : in std_logic;
          q : out std_logic_vector(4*ND-1 downto 0);
          co : out std_logic);
  end component;
begin
  u0 : bcdinc
    generic map (ND => 3)
    port map (d => d,
              ci => ci,
              q => q,
              co => co);
end architecture;
