library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_togreg_pair_dir is
  port (clk : in std_logic;
        rst : in std_logic;
        t_0 : in std_logic_vector(2 downto 0);
        q_0 : out std_logic_vector(2 downto 0);
        par_0 : out std_logic;
        t_1 : in std_logic_vector(3 downto 0);
        q_1 : out std_logic_vector(3 downto 0);
        par_1 : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_togreg_pair_dir is
  component togreg_dir1 is
    generic (W : integer := 5);
    port (clk : in std_logic;
          rst : in std_logic;
          t : in std_logic_vector(W-1 downto 0);
          q : out std_logic_vector(W-1 downto 0);
          par : out std_logic);
  end component;
begin
  u0 : togreg_dir1
    generic map (W => 3)
    port map (clk => clk,
              rst => rst,
              t => t_0,
              q => q_0,
              par => par_0);
  u1 : togreg_dir1
    generic map (W => 4)
    port map (clk => clk,
              rst => rst,
              t => t_1,
              q => q_1,
              par => par_1);
end architecture;
