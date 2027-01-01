-- std_logic_arith's relational operators in a process run once, evaluated
-- at compile time: SIGNED or UNSIGNED against SIGNED, UNSIGNED or INTEGER.
-- Bound as calls, their bodies compare CONV_SIGNED / CONV_UNSIGNED of the
-- operands (#2576); an INTEGER is truncated to the vector's length (+ 1
-- against an UNSIGNED).  Every check holds (nvc 1.23.1), so y = a.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_synopsys_arith_cmp_once is
  port (a : in  std_logic_vector(7 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl_synopsys_arith_cmp_once is
  signal c : std_logic_vector(7 downto 0);
begin
  process (all) is
    variable s0 : signed(3 downto 0);
    variable u0 : unsigned(3 downto 0);
  begin
    c <= (others => '1');
    s0 := x"4"; u0 := x"3";
    if not (s0 /= 5) then c(0) <= '0'; end if;
    if not (12 /= s0) then c(1) <= '0'; end if;
    if not (u0 < s0) then c(2) <= '0'; end if;
    s0 := x"d";
    if not (s0 < u0) then c(3) <= '0'; end if;
    if not (u0 >= s0) then c(4) <= '0'; end if;
    if not (abs s0 = signed'(x"3")) then c(5) <= '0'; end if;
    if not (u0 = 3) then c(6) <= '0'; end if;
    if not (s0 <= -3) then c(7) <= '0'; end if;
  end process;
  y <= a xor not c;
end architecture;
