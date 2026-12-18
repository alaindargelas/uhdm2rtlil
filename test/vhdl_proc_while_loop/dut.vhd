-- A `while` loop inside a VHDL PROCEDURE body (#2244).  The task-body
-- inliner had no case for it and dropped the loop with only a warning
-- ("Unsupported statement type 70 in task body"), so `lg` read `a`.
-- Both loops run a data-dependent number of times.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_proc_while_loop is
  port (a  : in  unsigned(3 downto 0);
        b  : in  unsigned(3 downto 0);
        lg : out unsigned(1 downto 0);
        pc : out unsigned(2 downto 0));
end entity;

architecture rtl of vhdl_proc_while_loop is
  -- floor(log2(v)), 0 for v = 0: a concurrent procedure call.
  procedure log2 (v : unsigned(3 downto 0); signal o : out unsigned(1 downto 0)) is
    variable c : unsigned(3 downto 0);
    variable k : unsigned(1 downto 0);
  begin
    c := v;
    k := "00";
    while c > 1 loop
      c := shift_right(c, 1);
      k := k + 1;
    end loop;
    o <= k;
  end procedure;

  -- Population count, clearing the lowest set bit each pass: called from
  -- a process, with a variable as the result.  The count bound only stops
  -- the loop on a metavalue input (simulation time 0).
  procedure popcount (v : unsigned(3 downto 0); n : out unsigned(2 downto 0)) is
    variable x   : unsigned(3 downto 0);
    variable cnt : unsigned(2 downto 0);
  begin
    x := v;
    cnt := "000";
    while x /= 0 and cnt < 4 loop
      x := x and (x - 1);
      cnt := cnt + 1;
    end loop;
    n := cnt;
  end procedure;
begin
  log2(a, lg);

  process (b)
    variable r : unsigned(2 downto 0);
  begin
    popcount(b, r);
    pc <= r;
  end process;
end architecture;
