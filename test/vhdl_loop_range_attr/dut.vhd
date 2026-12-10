-- `for i in x'range loop` over three kinds of prefix: an UNCONSTRAINED
-- constant in the process declarative part (index 0 to 3, ascending), a
-- `downto` port and a `to` variable.  Surelog lowers the loop to
-- `i := x'left; while x'low <= i and i <= x'high; i := i + (x'ascending ?
-- 1 : -1)`, and the reader imported every attribute as an empty value: the
-- loop ran once at i = 0 (or, read as a runtime guard, to the unroll cap),
-- and a select of the constant (`av(i)`) aborted the read.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_loop_range_attr is
  port (clk : in  std_logic;
        d   : in  std_logic_vector(7 downto 4);
        q   : out std_logic_vector(3 downto 0);
        p   : out std_logic_vector(3 downto 0);
        n   : out std_logic_vector(0 to 3));
end vhdl_loop_range_attr;

architecture rtl of vhdl_loop_range_attr is
begin
  process (clk)
    constant av : std_logic_vector := b"1101";
    variable r  : std_logic_vector(3 downto 0);
    variable u  : std_logic_vector(0 to 3);
  begin
    if rising_edge(clk) then
      for i in av'range loop
        r(i) := av(i) xor d(i + 4);
      end loop;
      for i in d'range loop
        p(i - 4) <= d(i) and av(7 - i);
      end loop;
      for i in u'range loop
        u(i) := d(7 - i);
      end loop;
      q <= r;
      n <= u;
    end if;
  end process;
end rtl;
