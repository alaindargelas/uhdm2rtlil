-- A procedure that passes its OWN formal as the out actual of another
-- procedure (GhdlVests tc1614): the inner call writes the outer formal.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_proc_formal_as_out_actual is
  port (a  : in  unsigned(3 downto 0);
        b  : in  unsigned(3 downto 0);
        y1 : out unsigned(5 downto 0);
        y2 : out unsigned(6 downto 0));
end entity;

architecture rtl of vhdl_proc_formal_as_out_actual is
  procedure one (variable o : out integer; x : in integer) is
  begin
    o := x + 3;
    return;
    o := 0;                         -- never reached
  end procedure;

  -- inout formal handed to `one` as its out actual, then read again
  procedure two (variable val : inout integer; k : in integer) is
  begin
    one(val, val + k);
    val := val * 2 - k;
  end procedure;

  -- out formal handed on through a NESTED procedure
  procedure three (variable r : out integer; x : in integer) is
    procedure inner (variable q : out integer; z : in integer) is
    begin
      q := z * 3;
    end procedure;
  begin
    inner(r, x);
  end procedure;
begin
  process (all)
    variable v1, v2 : integer;
  begin
    v1 := to_integer(a);
    two(v1, to_integer(b));
    y1 <= to_unsigned(v1, 6);
    three(v2, to_integer(a) + to_integer(b));
    y2 <= to_unsigned(v2, 7);
  end process;
end architecture;
