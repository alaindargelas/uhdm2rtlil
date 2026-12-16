library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity addk is
  generic (W : integer := 6;
           K : integer := -3);
  port (a : in unsigned(W-1 downto 0);
        y : out unsigned(W-1 downto 0);
        eqk : out boolean);
end entity;
architecture rtl of addk is
  constant KI : natural := K mod 2**W;
  constant KU : unsigned(W-1 downto 0) := to_unsigned(KI, W);
begin
  y   <= a + KU;
  eqk <= a = KU;
end architecture;
