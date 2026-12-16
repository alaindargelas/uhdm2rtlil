library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity stretch_dir2 is
  generic (N : integer := 3;
           CB : integer := 2);
  port (clk : in std_logic;
        rst_n : in std_logic;
        x : in std_logic;
        y : out std_logic);
end entity;
architecture rtl of stretch_dir2 is
  component stretch is
    generic (N : integer := 3;
             CB : integer := 2);
    port (clk : in std_logic;
          rst_n : in std_logic;
          x : in std_logic;
          y : out std_logic);
  end component;
begin
  u0 : stretch
    generic map (N => N, CB => CB)
    port map (clk => clk,
              rst_n => rst_n,
              x => x,
              y => y);
end architecture;
