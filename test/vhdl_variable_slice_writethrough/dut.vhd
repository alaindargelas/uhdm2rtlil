library ieee;
use ieee.std_logic_1164.all;

-- A process variable written only through a SLICE inside an if arm, read
-- later in the same clock.  The read must see the new value (a variable is
-- updated immediately); read_uhdm returned the registered value, a clock
-- late: the in-flight tracking skipped a write whose next-state temp is
-- ranged ($0\r[3:0]), which is the case when no statement writes the
-- whole variable.
entity vhdl_variable_slice_writethrough is
  port (
    clk : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(3 downto 0));
end vhdl_variable_slice_writethrough;

architecture rtl of vhdl_variable_slice_writethrough is
begin
  process (clk)
    variable r : std_logic_vector(7 downto 0);
  begin
    if rising_edge(clk) then
      if en = '1' then
        r(3 downto 0) := d(3 downto 0);
      else
        r(7 downto 4) := d(7 downto 4);
      end if;
      q <= r(3 downto 0) xor r(7 downto 4);
    end if;
  end process;
end rtl;
