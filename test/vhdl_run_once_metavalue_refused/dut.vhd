-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter, whose values are two-state.  A metavalue constant
-- (`x := X"U000"`) read as 0, so `x + y = X"XXXX"` (TRUE in a simulator:
-- std_logic_arith's "+" of a vector holding 'U' gives all 'X') computed
-- FALSE and drove a wrong value (NvcRegress synopsys2 check_5).  The read is
-- refused.  Twin: vhdl_run_once_var_slice.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_run_once_metavalue_refused is
  port (a : in std_logic; y : out std_logic);
end entity;

architecture rtl of vhdl_run_once_metavalue_refused is
  signal c : std_logic;
begin
  p: process (all) is
    variable x, s : unsigned(15 downto 0);
  begin
    x := X"U000";
    s := x + conv_unsigned(1, 16);
    c <= '0';
    if std_logic_vector(s) = X"XXXX" then c <= '1'; end if;
  end process;
  y <= a xor not c;
end architecture;
