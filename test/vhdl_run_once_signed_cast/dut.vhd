-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter.  That interpreter could not compute a conversion
-- `signed(x)` / `unsigned(x)` (vpiCastOp) and refused the read (#2481);
-- Surelog #4916 writes one for every std_logic_arith UNSIGNED-vs-SIGNED
-- relation (`signed('0' & u) < s`).  And it read a SIGNED vector by its
-- bits as an unsigned number: "11100" was 28, not -4, so `s1 < s2` and
-- `s1 > 3` were both wrong.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_run_once_signed_cast is
  port (a : in std_logic_vector(5 downto 0);
        y : out std_logic_vector(5 downto 0));
end entity;

architecture vhdl_run_once_signed_cast of vhdl_run_once_signed_cast is
  signal c1, c2, c3, c4, c5, c6 : boolean;
begin
  p: process (all) is
    variable s0, s1, s2 : signed(4 downto 0);
    variable u0, u1     : unsigned(3 downto 0);
  begin
    s0 := "00100";   --  4
    s1 := "11100";   -- -4
    s2 := "00001";   --  1
    u0 := x"3";
    u1 := x"F";
    c1 <= signed('0' & u0) < s0;     --  3 < 4
    c2 <= s1 < s2;                   -- -4 < 1
    c3 <= not (s1 > 3);              -- -4 > 3 is false
    c4 <= unsigned(s1) = 28;         -- the bits of -4, unsigned
    c5 <= signed('0' & u1) > s1;     -- 15 > -4
    c6 <= signed(u1) < 0;            -- "1111" is -1
  end process;
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
  y(4) <= a(4) when c5 else not a(4);
  y(5) <= a(5) when c6 else not a(5);
end architecture;
