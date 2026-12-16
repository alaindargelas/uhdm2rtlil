library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_addk_dir_pair is
  port (a_0 : in std_logic_vector(3 downto 0);
        y_0 : out std_logic_vector(3 downto 0);
        eqk_0 : out std_logic;
        a_1 : in std_logic_vector(4 downto 0);
        y_1 : out std_logic_vector(4 downto 0);
        eqk_1 : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_addk_dir_pair is
  component addk_pair1 is
    generic (W : integer := 6;
             K : integer := -3);
    port (a_0 : in unsigned(W-1 downto 0);
          y_0 : out unsigned(W-1 downto 0);
          eqk_0 : out boolean;
          a_1 : in unsigned((W+1)-1 downto 0);
          y_1 : out unsigned((W+1)-1 downto 0);
          eqk_1 : out boolean);
  end component;
  signal u0_a_0 : unsigned(3 downto 0);
  signal u0_y_0 : unsigned(3 downto 0);
  signal u0_eqk_0 : boolean;
  signal u0_a_1 : unsigned(4 downto 0);
  signal u0_y_1 : unsigned(4 downto 0);
  signal u0_eqk_1 : boolean;
begin
  u0_a_0 <= unsigned(a_0);
  y_0 <= std_logic_vector(u0_y_0);
  eqk_0 <= '1' when u0_eqk_0 else '0';
  u0_a_1 <= unsigned(a_1);
  y_1 <= std_logic_vector(u0_y_1);
  eqk_1 <= '1' when u0_eqk_1 else '0';
  u0 : addk_pair1
    generic map (W => 4, K => -2)
    port map (a_0 => u0_a_0,
              y_0 => u0_y_0,
              eqk_0 => u0_eqk_0,
              a_1 => u0_a_1,
              y_1 => u0_y_1,
              eqk_1 => u0_eqk_1);
end architecture;
