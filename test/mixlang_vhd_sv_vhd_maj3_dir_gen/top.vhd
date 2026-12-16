library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_maj3_dir_gen is
  port (a : in std_logic_vector(5 downto 0);
        b : in std_logic_vector(5 downto 0);
        c : in std_logic_vector(5 downto 0);
        y : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_maj3_dir_gen is
  component maj3_gen1 is
    generic (W : integer := 4);
    port (a : in std_logic_vector(3*(W)-1 downto 0);
          b : in std_logic_vector(3*(W)-1 downto 0);
          c : in std_logic_vector(3*(W)-1 downto 0);
          y : out std_logic_vector(3*(W)-1 downto 0));
  end component;
begin
  u0 : maj3_gen1
    generic map (W => 2)
    port map (a => a,
              b => b,
              c => c,
              y => y);
end architecture;
