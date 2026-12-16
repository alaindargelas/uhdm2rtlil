library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_shreg_dir_gen is
  port (clk : in std_logic;
        rst : in std_logic;
        en : in std_logic_vector(1 downto 0);
        d : in std_logic_vector(5 downto 0);
        q : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_shreg_dir_gen is
  component shreg_gen1 is
    generic (W : integer := 4;
             DEPTH : integer := 3);
    port (clk : in std_logic;
          rst : in std_logic;
          en : in std_logic_vector(1 downto 0);
          d : in std_logic_vector(2*(W)-1 downto 0);
          q : out std_logic_vector(2*(W)-1 downto 0));
  end component;
begin
  u0 : shreg_gen1
    generic map (W => 3, DEPTH => 2)
    port map (clk => clk,
              rst => rst,
              en => en,
              d => d,
              q => q);
end architecture;
