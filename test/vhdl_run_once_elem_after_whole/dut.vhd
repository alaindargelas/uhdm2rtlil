-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter.  An element write to a signal after a whole write
-- (`d <= "0000"; d(2) <= '1';`) landed in the interpreter's element map,
-- and the write-back, trusting the whole value, dropped it: d read 0000
-- (#2496).  Both directions of range; a process local is what makes
-- the interpreter run the process (the comb lowering was right).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_run_once_elem_after_whole is
  port (a : in std_logic_vector(9 downto 0);
        y : out std_logic_vector(9 downto 0));
end entity;

architecture rtl of vhdl_run_once_elem_after_whole is
  signal d : std_logic_vector(3 downto 0);   -- expect "0101"
  signal u : std_logic_vector(0 to 3);       -- expect "0110"
  signal r : std_logic_vector(1 downto 0);   -- expect "10"
begin
  p: process (all) is
    variable n : integer := 2;   -- a local: the interpreter runs the process
  begin
    d <= "0000";
    d(0) <= '1';
    d(n) <= '1';
    u <= (others => '0');
    u(n - 1) <= '1';
    u(n) <= '1';
  end process;
  q: process (all) is
    variable k : integer := 0;
  begin
    r <= "11";
    r(k) <= '0';
  end process;
  y(3 downto 0) <= a(3 downto 0) xor not d xor "1010";
  y(7 downto 4) <= a(7 downto 4) xor not u xor "1001";
  y(9 downto 8) <= a(9 downto 8) xor not r xor "01";
end architecture;
