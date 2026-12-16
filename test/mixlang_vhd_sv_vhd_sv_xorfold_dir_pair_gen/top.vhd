library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_xorfold_dir_pair_gen is
  port (a_0 : in std_logic_vector(11 downto 0);
        y_0 : out std_logic_vector(5 downto 0);
        a_1 : in std_logic_vector(23 downto 0);
        y_1 : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_xorfold_dir_pair_gen is
  component xorfold_pair1 is
    generic (W : integer := 4;
             K : integer := 3);
    port (a_0 : in std_logic_vector(2*(W*K)-1 downto 0);
          y_0 : out std_logic_vector(2*(W)-1 downto 0);
          a_1 : in std_logic_vector(2*((W+1)*(K+1))-1 downto 0);
          y_1 : out std_logic_vector(2*((W+1))-1 downto 0));
  end component;
begin
  u0 : xorfold_pair1
    generic map (W => 3, K => 2)
    port map (a_0 => a_0,
              y_0 => y_0,
              a_1 => a_1,
              y_1 => y_1);
end architecture;
