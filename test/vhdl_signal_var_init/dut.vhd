-- VHDL initial values (#2102): a signal with an initial value that a
-- clocked process writes (r), a memory signal initialised by an aggregate
-- (mem), a clocked-process variable with an initial value (acc) and a
-- signal nothing writes (c).  Each is its value at time 0.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_signal_var_init is
  port (clk : in std_logic; en : in std_logic; a : in std_logic_vector(3 downto 0);
        q, k, v, m : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of vhdl_signal_var_init is
  signal r : unsigned(3 downto 0) := "1010";
  signal c : std_logic_vector(3 downto 0) := x"5";
  type rom_t is array (0 to 3) of std_logic_vector(3 downto 0);
  signal mem : rom_t := (0 => x"1", 1 => x"2", 2 => x"4", 3 => x"8");
begin
  process (clk)
    variable acc : unsigned(3 downto 0) := "0110";
  begin
    if rising_edge(clk) then
      if en = '1' then r <= r + 1; acc := acc + unsigned(a); end if;
      if en = '0' then mem(to_integer(unsigned(a(1 downto 0)))) <= a; end if;
      v <= std_logic_vector(acc);
    end if;
  end process;
  q <= std_logic_vector(r);
  k <= c xor a;
  m <= mem(to_integer(unsigned(a(3 downto 2))));
end architecture;
