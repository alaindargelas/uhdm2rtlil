-- A `process (all)` whose only call is a PACKAGE procedure reads no signal
-- through it: the body can name only its formals.  The process carries state
-- in a variable it reads before the call writes it, so it runs once, through
-- the reader's interpreter, which now runs the call: each formal bound to its
-- actual (a default filled in), the body in a frame of its own, and each
-- inout formal copied back (GhdlVests tc163's `P1(r => x)`).  Counted as a
-- signal read, the call sent the process to the combinational lowering,
-- where `x = 1` before the call read x's FINAL value (0) and was false.
package vhdl_run_once_proc_call_state_pkg is
  procedure p1 (p : in integer := 0; r : inout integer);
  procedure acc (k : in integer; r : inout integer);
end package;

package body vhdl_run_once_proc_call_state_pkg is
  procedure p1 (p : in integer := 0; r : inout integer) is
  begin
    r := p / 3;
  end procedure;
  procedure acc (k : in integer; r : inout integer) is
  begin
    r := r * 10 + k;
  end procedure;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_run_once_proc_call_state_pkg.all;

entity vhdl_run_once_proc_call_state is
  port (a : in std_logic_vector(4 downto 0);
        y : out std_logic_vector(4 downto 0));
end entity;

architecture rtl of vhdl_run_once_proc_call_state is
  signal c1, c2, c3, c4, c5 : boolean;
begin
  p: process (all) is
    variable x : integer := 1;
    variable n : integer := 4;
  begin
    c1 <= x = 1;          -- before the call: the initial value
    p1 (r => x);          -- p defaults to 0: x := 0
    c2 <= x = 0;
    p1 (9, x);            -- x := 3
    c3 <= x = 3;
    acc (7, n);           -- inout read and written: 47
    acc (2, n);           -- 472
    c4 <= n = 472;
    c5 <= x + n = 475;
  end process;
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
  y(4) <= a(4) when c5 else not a(4);
end architecture;
