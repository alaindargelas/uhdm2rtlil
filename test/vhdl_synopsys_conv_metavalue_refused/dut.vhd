-- CONV_INTEGER of a SIGNED with a metavalue, in a function a run-once
-- process evaluates: it stays refused by name.  The Synopsys source zeroes
-- a metavalue bit with a warning ("1X00" gives -8); nvc 1.23.1 returns 0
-- instead.  A model that turned the operand into an X constant compared
-- X = -8 as true (#2576).
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
entity vhdl_synopsys_conv_metavalue_refused is
  port (a : in std_logic; y : out std_logic);
end entity;
architecture rtl of vhdl_synopsys_conv_metavalue_refused is
  function toint(x : signed) return integer is
  begin
    return conv_integer(x);
  end function;
  signal c : std_logic;
begin
  process(all)
    variable s : signed(3 downto 0);
  begin
    s := "1X00";
    c <= '1';
    if toint(s) = -8 then c <= '0'; end if;
  end process;
  y <= a xor c;
end architecture;
