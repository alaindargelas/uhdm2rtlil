library ieee;
use ieee.std_logic_1164.all;
library ieee;
use ieee.numeric_std.all;
entity tb_nvc is end entity;
architecture t of tb_nvc is
  signal a, y : bit_vector(3 downto 0);
begin
  u : entity work.vhdl19_loop_bound_64 port map (a, y);
  process
  begin
    for k in 0 to 15 loop
      a <= to_bitvector(std_logic_vector(to_unsigned(k, 4)));
      wait for 1 ns;
      report "a=" & to_string(a) & " y=" & to_string(y);
    end loop;
    wait;
  end process;
end architecture;
