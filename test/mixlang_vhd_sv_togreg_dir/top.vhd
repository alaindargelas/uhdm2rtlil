library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_togreg_dir is
  port (clk : in std_logic;
        rst : in std_logic;
        t : in std_logic_vector(4 downto 0);
        q : out std_logic_vector(4 downto 0);
        par : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_togreg_dir is
  component togreg is
    generic (W : integer := 5);
    port (clk : in std_logic;
          rst : in std_logic;
          t : in std_logic_vector(W-1 downto 0);
          q : out std_logic_vector(W-1 downto 0);
          par : out std_logic);
  end component;
begin
  u0 : togreg
    generic map (W => 5)
    port map (clk => clk,
              rst => rst,
              t => t,
              q => q,
              par => par);
end architecture;
