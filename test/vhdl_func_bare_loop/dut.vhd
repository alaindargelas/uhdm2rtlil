-- A bare `loop ... exit when i = a'right; i := i + 1; end loop` in a
-- function, over `variable i : integer range a'range` (NvcRegress
-- issue367).  Neither the compile-time evaluator nor the function inliner
-- had a case for a bare loop: it was skipped and r1 returned its initial
-- value.  `i` starts at a'left, read through the call's argument.
-- nvc 1.23.1: r1(x) = not x.
entity vhdl_func_bare_loop is
  port (a : in  bit_vector(1 to 3);
        y : out bit_vector(1 to 3);    -- r1(a), inlined
        z : out bit_vector(1 to 3));   -- a xor r1("101"), folded
end entity;
architecture test of vhdl_func_bare_loop is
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
begin
    y <= r1(a);
    z <= a xor r1("101");
end architecture;
