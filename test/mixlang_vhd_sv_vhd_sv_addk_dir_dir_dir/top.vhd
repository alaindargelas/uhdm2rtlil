library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_addk_dir_dir_dir is
  port (a : in std_logic_vector(4 downto 0);
        y : out std_logic_vector(4 downto 0);
        eqk : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_addk_dir_dir_dir is
  component addk_dir1 is
    generic (W : integer := 6;
             K : integer := -3);
    port (a : in unsigned(W-1 downto 0);
          y : out unsigned(W-1 downto 0);
          eqk : out boolean);
  end component;
  signal u0_a : unsigned(4 downto 0);
  signal u0_y : unsigned(4 downto 0);
  signal u0_eqk : boolean;
begin
  u0_a <= unsigned(a);
  y <= std_logic_vector(u0_y);
  eqk <= '1' when u0_eqk else '0';
  u0 : addk_dir1
    generic map (W => 5, K => -9)
    port map (a => u0_a,
              y => u0_y,
              eqk => u0_eqk);
end architecture;
