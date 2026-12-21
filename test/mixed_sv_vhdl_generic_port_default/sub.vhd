library ieee;
use ieee.std_logic_1164.all;
entity sub is
  generic (G : natural := 0);
  port (a : in  std_logic_vector(7 downto 0);
        b : in  std_logic_vector(7 downto 0) := x"10";
        y : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of sub is
begin
  y <= a xor b;
end architecture;
