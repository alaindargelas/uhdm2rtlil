library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity gray2bin is
  generic (W : integer := 6);
  port (g : in std_logic_vector(W-1 downto 0);
        b : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of gray2bin is
begin
  process (g)
    variable t : std_logic;
  begin
    t := '0';
    for k in W-1 downto 0 loop
      t := t xor g(k);
      b(k) <= t;
    end loop;
  end process;
end architecture;
