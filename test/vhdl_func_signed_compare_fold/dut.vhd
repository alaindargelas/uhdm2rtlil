-- A function returning `signed(a) < signed(b)` over UNSIGNED formals, folded
-- at compile time: the evaluator compared two narrow constants by their
-- unsigned value, so "11100" (-4) < "00001" read FALSE (#2557, in a run-once
-- process) and "1111" (-1) > "0111" read TRUE (GhdlSynth issue1310, a
-- concurrent call of constants).  The same call of signals was right.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_func_signed_compare_fold is
  port (a : in std_logic_vector(5 downto 0);
        u, v : in unsigned(4 downto 0);
        y : out std_logic_vector(5 downto 0);
        z : out std_logic);
end entity;

architecture rtl of vhdl_func_signed_compare_fold is
  function lts(l, r : unsigned) return boolean is
  begin
    return signed(l) < signed(r);
  end function;
  function gts(l, r : unsigned) return boolean is
  begin
    return signed(l) > signed(r);
  end function;
  function ges(l, r : unsigned) return boolean is
  begin
    return signed(l) >= signed(r);
  end function;
  signal c0, c1, c2, c3, c4, c5 : boolean;
begin
  p: process (all) is
    variable s1 : std_logic_vector(4 downto 0);
    variable s2 : std_logic_vector(4 downto 0);
  begin
    s1 := "11100";     -- -4
    s2 := "00001";     --  1
    c0 <= lts(unsigned(s1), unsigned(s2));          -- -4 < 1
    c1 <= signed(s1) < signed(s2);                   -- inline, already right
    c2 <= not gts(unsigned(s1), unsigned(s2));       -- -4 > 1 is false
  end process;
  c3 <= not gts(unsigned'("1111"), unsigned'("0111"));   -- -1 > 7 is false
  c4 <= ges(unsigned'("0111"), unsigned'("1000"));       --  7 >= -8
  c5 <= lts(unsigned'("10000"), unsigned'("01111"));     -- -16 < 15
  y(0) <= a(0) when c0 else not a(0);
  y(1) <= a(1) when c1 else not a(1);
  y(2) <= a(2) when c2 else not a(2);
  y(3) <= a(3) when c3 else not a(3);
  y(4) <= a(4) when c4 else not a(4);
  y(5) <= a(5) when c5 else not a(5);
  z <= '1' when lts(u, v) else '0';                    -- the call of signals
end architecture;
