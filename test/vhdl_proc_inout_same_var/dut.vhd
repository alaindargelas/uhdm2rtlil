-- A procedure's IN actual reads the variable's current value even when an
-- OUT of the same call, or of the previous loop iteration, writes it
-- (#2139, #2142): the same variable as IN and OUT, different elements of
-- one variable, and a ripple carry threaded through a loop.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_proc_inout_same_var is
  port (a, b : in std_logic_vector(3 downto 0); cin : in std_logic;
        y    : out std_logic;
        e    : out std_logic;
        s    : out std_logic_vector(4 downto 0));
end entity;

architecture rtl of vhdl_proc_inout_same_var is
  procedure inv(x : in std_logic; o : out std_logic) is
  begin
    o := not x;
  end procedure;
  procedure andp(x, z : in std_logic; o : out std_logic) is
  begin
    o := x and z;
  end procedure;
  procedure fa(x, z, ci : in std_logic; sm, co : out std_logic) is
  begin
    sm := x xor z xor ci;
    co := (x and z) or (ci and (x xor z));
  end procedure;
begin
  process (all)
    variable c : std_logic;
  begin
    c := a(0);
    inv(c, c);
    y <= c xor b(0);
  end process;

  process (all)
    variable cy : std_logic_vector(0 to 1);
  begin
    cy(0) := cin;
    andp(a(1), cy(0), cy(1));
    e <= cy(1) xor b(1);
  end process;

  process (all)
    variable c, si : std_logic;
  begin
    c := cin;
    for i in 0 to 3 loop
      fa(a(i), b(i), c, si, c);
      s(i) <= si;
    end loop;
    s(4) <= c;
  end process;
end architecture;
