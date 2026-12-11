-- VHDL-2008 implicit condition as the async reset of a clocked process:
-- `if rst then` (active high) and `if not rstn then` (active low), with
-- no `= '1'` / `= '0'`.  GHDL issue1977 (triangularcounter).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_bare_reset is
  port (clk  : in  std_logic;
        rst  : in  std_logic;
        rstn : in  std_logic;
        en   : in  std_logic;
        d    : in  unsigned(3 downto 0);
        q1   : out unsigned(3 downto 0);
        q2   : out unsigned(3 downto 0));
end entity;

architecture rtl of vhdl_bare_reset is
  signal c1 : unsigned(3 downto 0);
  signal c2 : unsigned(3 downto 0);
begin
  process (rst, clk)
  begin
    if rst then
      c1 <= (others => '0');
    elsif rising_edge(clk) then
      if en then
        c1 <= c1 + d;
      end if;
    end if;
  end process;

  process (rstn, clk)
  begin
    if not rstn then
      c2 <= "1010";
    elsif rising_edge(clk) then
      c2 <= c2 xor d;
    end if;
  end process;

  q1 <= c1;
  q2 <= c2;
end architecture;
