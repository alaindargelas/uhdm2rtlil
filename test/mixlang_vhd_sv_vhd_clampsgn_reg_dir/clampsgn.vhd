library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity clampsgn is
  generic (W : integer := 8;
           LIM : integer := 20);
  port (x : in signed(W-1 downto 0);
        y : out signed(W-1 downto 0);
        hit : out std_logic);
end entity;
architecture rtl of clampsgn is
begin
  y   <= to_signed(LIM, W)  when x > LIM else
         to_signed(-LIM, W) when x < -LIM else x;
  hit <= '1' when x > LIM or x < -LIM else '0';
end architecture;
