-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter.  A SLICE of one of its own variables (`a(8 to 15)`,
-- `x * a(8 to 15)`) was imported without the interpreter's values: it read
-- the module wire, folded to nothing, and the whole read was refused
-- ("a slice that does not fold to a constant", NvcRegress synopsys2).  And a
-- slice of a SIGNED read as an unsigned number: X"f5" was 245, not -11.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_run_once_var_slice is
  port (a : in std_logic_vector(7 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl_run_once_var_slice is
  signal c : std_logic_vector(7 downto 0);
begin
  p: process (all) is
    variable x      : unsigned(15 downto 0);
    variable u      : unsigned(0 to 15);
    variable d      : unsigned(15 downto 0);
    variable sa, sb : signed(0 to 15);
  begin
    x := conv_unsigned(122, 16);
    u := X"1234";
    d := X"5678";
    sa := X"fff5";
    sb := X"0ff5";
    c <= (others => '0');
    if u(8 to 15) = 16#34# then c(0) <= '1'; end if;           -- ascending: low byte
    if u(0 to 7) = 16#12# then c(1) <= '1'; end if;            -- ascending: high byte
    if d(7 downto 0) = 16#78# then c(2) <= '1'; end if;
    if d(15 downto 8) = 16#56# then c(3) <= '1'; end if;
    if x * u(8 to 15) = 6344 then c(4) <= '1'; end if;        -- 122 * 16#34#
    if x + d(11 downto 4) = 225 then c(5) <= '1'; end if;     -- 122 + 16#67#
    if sa = sb(8 to 15) then c(6) <= '1'; end if;             -- -11 = -11
    if not (sb(8 to 15) > 0) then c(7) <= '1'; end if;        -- -11 > 0 is false
  end process;
  y <= a xor not c;   -- every check holds: y = a
end architecture;
