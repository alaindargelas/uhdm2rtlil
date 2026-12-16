library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity xorfold_gen2 is
  generic (W : integer := 4;
           K : integer := 3);
  port (a : in std_logic_vector(2*(W*K)-1 downto 0);
        y : out std_logic_vector(2*(W)-1 downto 0));
end entity;
architecture rtl of xorfold_gen2 is
  component xorfold is
    generic (W : integer := 4;
             K : integer := 3);
    port (a : in std_logic_vector(W*K-1 downto 0);
          y : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : xorfold
      generic map (W => W, K => K)
      port map (a => a(i*(W*K)+(W*K)-1 downto i*(W*K)),
                y => y(i*(W)+(W)-1 downto i*(W)));
  end generate;
end architecture;
