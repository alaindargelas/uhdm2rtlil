library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity maj3 is
  generic (W : integer := 4);
  port (a : in std_logic_vector(W-1 downto 0);
        b : in std_logic_vector(W-1 downto 0);
        c : in std_logic_vector(W-1 downto 0);
        y : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of maj3 is
begin
  y <= (a and b) or (a and c) or (b and c);
end architecture;
