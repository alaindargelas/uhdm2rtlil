library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_clampsgn_dir_gen is
  port (x : in std_logic_vector(11 downto 0);
        y : out std_logic_vector(11 downto 0);
        hit : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_clampsgn_dir_gen is
  component clampsgn_gen1 is
    generic (W : integer := 8;
             LIM : integer := 20);
    port (x : in signed(2*(W)-1 downto 0);
          y : out signed(2*(W)-1 downto 0);
          hit : out std_logic_vector(1 downto 0));
  end component;
  signal u0_x : signed(11 downto 0);
  signal u0_y : signed(11 downto 0);
begin
  u0_x <= signed(x);
  y <= std_logic_vector(u0_y);
  u0 : clampsgn_gen1
    generic map (W => 6, LIM => 10)
    port map (x => u0_x,
              y => u0_y,
              hit => hit);
end architecture;
