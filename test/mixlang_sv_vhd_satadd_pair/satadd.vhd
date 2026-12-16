library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satadd is
  generic (W : integer := 8);
  port (a : in unsigned(W-1 downto 0);
        b : in unsigned(W-1 downto 0);
        s : out unsigned(W-1 downto 0);
        ovf : out std_logic);
end entity;
architecture rtl of satadd is
  signal t : unsigned(W downto 0);
begin
  t   <= ('0' & a) + ('0' & b);
  s   <= (others => '1') when t(W) = '1' else t(W-1 downto 0);
  ovf <= t(W);
end architecture;
