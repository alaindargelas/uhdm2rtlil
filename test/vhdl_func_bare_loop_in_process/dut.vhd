-- A function holding a bare `loop` or a `while` loop, called in a
-- PROCESS (NvcRegress issue367).  A call in a process went to the SSA
-- function inliner, which has no loop case: it dropped the loop with
-- "Unsupported statement type" and the result kept its locals' start
-- values.  Such a call is now inlined by process_function_with_context,
-- whose statement importer unrolls both loops.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_bare_loop_in_process is
  port (a : in  bit_vector(1 to 4);
        b : in  std_logic_vector(3 downto 0);
        y : out bit_vector(1 to 4);              -- r1(a): not a, by a bare loop
        n : out integer range 0 to 4);           -- trailing zeros of b, by a while
end entity;
architecture test of vhdl_func_bare_loop_in_process is
    function r1 (a : bit_vector) return bit_vector is
        variable ret : bit_vector(a'range);
        variable i : integer range a'range;
    begin
        loop
            ret(i) := not a(i);
            exit when i = a'right;
            i := i + 1;
        end loop;
        return ret;
    end function;
    function tz (v : std_logic_vector(3 downto 0)) return integer is
        variable k : integer range 0 to 4 := 0;
    begin
        while k < 4 and v(k) = '0' loop
            k := k + 1;
        end loop;
        return k;
    end function;
begin
    process (all) is
        variable t : bit_vector(1 to 4);
    begin
        t := r1(a);
        y <= t;
        n <= tz(b);
    end process;
end architecture;
