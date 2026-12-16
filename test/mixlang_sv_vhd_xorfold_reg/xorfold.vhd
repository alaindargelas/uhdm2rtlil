library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity xorfold is
  generic (W : integer := 4;
           K : integer := 3);
  port (a : in std_logic_vector(W*K-1 downto 0);
        y : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of xorfold is
begin
  process (a)
    variable t : std_logic_vector(W-1 downto 0);
  begin
    t := (others => '0');
    for k in 0 to K-1 loop
      t := t xor a(k*W + W-1 downto k*W);
    end loop;
    y <= t;
  end process;
end architecture;
