library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satnarrow is
  generic (WI : integer := 8;
           WO : integer := 5);
  port (x : in signed(WI-1 downto 0);
        y : out signed(WO-1 downto 0);
        sat : out std_logic);
end entity;
architecture rtl of satnarrow is
  constant HI : integer := 2**(WO-1) - 1;
  constant LO : integer := -(2**(WO-1));
begin
  y   <= to_signed(HI, WO) when x > HI else
         to_signed(LO, WO) when x < LO else resize(x, WO);
  sat <= '1' when x > HI or x < LO else '0';
end architecture;
