library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_stretch_gen_dir_dir is
  port (clk : in std_logic;
        rst_n : in std_logic;
        x : in std_logic_vector(1 downto 0);
        y : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_stretch_gen_dir_dir is
  component stretch_dir1 is
    generic (N : integer := 3;
             CB : integer := 2);
    port (clk : in std_logic;
          rst_n : in std_logic;
          x : in std_logic;
          y : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : stretch_dir1
      generic map (N => i+2, CB => 2)
      port map (clk => clk,
                rst_n => rst_n,
                x => x(i),
                y => y(i));
  end generate;
end architecture;
