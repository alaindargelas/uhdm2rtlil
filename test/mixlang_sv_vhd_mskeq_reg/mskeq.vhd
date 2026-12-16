library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mskeq is
  generic (W : integer := 6);
  port (a : in std_logic_vector(W-1 downto 0);
        b : in std_logic_vector(W-1 downto 0);
        m : in std_logic_vector(W-1 downto 0);
        eq : out boolean;
        diff : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of mskeq is
  signal dv : std_logic_vector(W-1 downto 0);
begin
  dv   <= (a xor b) and m;
  diff <= dv;
  eq   <= dv = (dv'range => '0');
end architecture;
