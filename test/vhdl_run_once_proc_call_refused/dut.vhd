-- A run-once process (it reads its variable v before the call writes it)
-- whose package procedure takes a VECTOR formal, which the interpreter does
-- not run.  Its fallback, the combinational lowering from the variables'
-- initial values, does not see what the call writes, so the read is refused
-- by name rather than lowered with v's initial value after the call.
-- Twin: vhdl_run_once_proc_call_state (integer formals, run).
library ieee;
use ieee.std_logic_1164.all;

package vhdl_run_once_proc_call_refused_pkg is
  procedure inv (r : inout std_logic_vector(3 downto 0));
end package;

package body vhdl_run_once_proc_call_refused_pkg is
  procedure inv (r : inout std_logic_vector(3 downto 0)) is
  begin
    r := not r;
  end procedure;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_run_once_proc_call_refused_pkg.all;

entity vhdl_run_once_proc_call_refused is
  port (a : in std_logic_vector(1 downto 0);
        y : out std_logic_vector(1 downto 0));
end entity;

architecture rtl of vhdl_run_once_proc_call_refused is
  signal c0, c1 : boolean;
begin
  p: process (all) is
    variable v : std_logic_vector(3 downto 0) := "0101";
  begin
    c0 <= v = "0101";
    inv (v);
    c1 <= v = "1010";
  end process;
  y(0) <= a(0) when c0 else not a(0);
  y(1) <= a(1) when c1 else not a(1);
end architecture;
