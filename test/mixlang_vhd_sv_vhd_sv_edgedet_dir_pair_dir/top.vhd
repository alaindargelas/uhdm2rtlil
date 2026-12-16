library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_edgedet_dir_pair_dir is
  port (clk : in std_logic;
        rst : in std_logic;
        x_0 : in std_logic_vector(2 downto 0);
        p_0 : out std_logic_vector(2 downto 0);
        x_1 : in std_logic_vector(2 downto 0);
        p_1 : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_edgedet_dir_pair_dir is
  component edgedet_pair1 is
    generic (W : integer := 4);
    port (clk : in std_logic;
          rst : in std_logic;
          x_0 : in std_logic_vector(W-1 downto 0);
          p_0 : out std_logic_vector(W-1 downto 0);
          x_1 : in std_logic_vector(W-1 downto 0);
          p_1 : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : edgedet_pair1
    generic map (W => 3)
    port map (clk => clk,
              rst => rst,
              x_0 => x_0,
              p_0 => p_0,
              x_1 => x_1,
              p_1 => p_1);
end architecture;
