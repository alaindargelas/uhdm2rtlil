library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity popcnt is
  generic (W : integer := 8;
           CW : integer := 4);
  port (a : in std_logic_vector(W-1 downto 0);
        c : out unsigned(CW-1 downto 0));
end entity;
architecture rtl of popcnt is
begin
  process (a)
    variable n : unsigned(CW-1 downto 0);
  begin
    n := (others => '0');
    for k in a'range loop
      if a(k) = '1' then n := n + 1; end if;
    end loop;
    c <= n;
  end process;
end architecture;
