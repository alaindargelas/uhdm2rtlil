-- A clocked process whose edge is ANDed with an enable in the same
-- condition (GHDL dff03 dff02): `if rising_edge (clk) and en = '1'`.
-- The edge is the clock and the rest a load enable, in the plain form,
-- with an asynchronous reset, and with the enable first.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_edge_and_enable is
  port (clk, rst, en1, en2 : in std_logic;
        d                  : in std_logic_vector(3 downto 0);
        q1, q2, q3         : out std_logic_vector(3 downto 0));
end vhdl_edge_and_enable;

architecture behav of vhdl_edge_and_enable is
begin
  process (clk) is
  begin
    if rising_edge (clk) and en1 = '1' then
      q1 <= d;
    end if;
  end process;

  process (clk, rst) is
  begin
    if rst = '1' then
      q2 <= "0000";
    elsif rising_edge (clk) and en1 = '1' and en2 = '0' then
      q2 <= not d;
    end if;
  end process;

  process (clk) is
  begin
    if en2 = '1' and falling_edge (clk) then
      q3 <= d;
    end if;
  end process;
end behav;
