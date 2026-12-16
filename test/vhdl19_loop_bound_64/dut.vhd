-- VHDL-2019 64-bit INTEGER loop bounds.  The range 2**31 - 1 to 2**31 has
-- two iterations; read through RTLIL::Const::as_int(), which keeps the low
-- 32 bits, its bounds became 2147483647 and -2147483648 and the loop ran
-- zero times.  The count reaches the port as y = a + 2.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl19_loop_bound_64 is
  port (a : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl19_loop_bound_64 is
begin
  process (a)
    variable n : unsigned(3 downto 0);
  begin
    n := unsigned(to_stdlogicvector(a));
    for i in 2**31 - 1 to 2**31 loop
      n := n + 1;
    end loop;
    y <= to_bitvector(std_logic_vector(n));
  end process;
end architecture;
