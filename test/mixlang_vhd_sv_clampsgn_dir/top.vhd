library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_clampsgn_dir is
  port (x : in signed(7 downto 0);
        y : out signed(7 downto 0);
        hit : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_clampsgn_dir is
  component clampsgn is
    generic (W : integer := 8;
             LIM : integer := 20);
    port (x : in signed(W-1 downto 0);
          y : out signed(W-1 downto 0);
          hit : out std_logic);
  end component;
begin
  u0 : clampsgn
    generic map (W => 8, LIM => 100)
    port map (x => x,
              y => y,
              hit => hit);
end architecture;
