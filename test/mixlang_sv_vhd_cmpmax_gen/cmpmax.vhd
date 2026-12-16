library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity cmpmax is
  generic (W : integer := 8;
           SGN : boolean := false);
  port (a : in std_logic_vector(W-1 downto 0);
        b : in std_logic_vector(W-1 downto 0);
        gt : out std_logic;
        mx : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of cmpmax is
  signal g : boolean;
begin
  g  <= signed(a) > signed(b) when SGN else unsigned(a) > unsigned(b);
  gt <= '1' when g else '0';
  mx <= a when g else b;
end architecture;
