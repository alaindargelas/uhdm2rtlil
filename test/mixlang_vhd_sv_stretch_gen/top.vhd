library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_stretch_gen is
  port (clk : in std_logic;
        rst_n : in std_logic;
        x : in std_logic_vector(2 downto 0);
        y : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_stretch_gen is
  component stretch is
    generic (N : integer := 3;
             CB : integer := 2);
    port (clk : in std_logic;
          rst_n : in std_logic;
          x : in std_logic;
          y : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 3-1 generate
    u : stretch
      generic map (N => i+1, CB => 2)
      port map (clk => clk,
                rst_n => rst_n,
                x => x(i),
                y => y(i));
  end generate;
end architecture;
