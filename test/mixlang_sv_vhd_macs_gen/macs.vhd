library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity macs is
  generic (W : integer := 4);
  port (a : in signed(W-1 downto 0);
        b : in signed(W-1 downto 0);
        c : in signed(2*W-1 downto 0);
        y : out signed(2*W-1 downto 0));
end entity;
architecture rtl of macs is
begin
  y <= a * b + c;
end architecture;
