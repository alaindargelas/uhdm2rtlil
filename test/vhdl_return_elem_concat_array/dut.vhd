-- A function returning `element & array` DIRECTLY, with an unconstrained
-- return type (#2279): the return width measured only the element (the
-- qualified aggregate `integer_vector'(0 => init)` and a local constant of
-- a constrained array type were not measured), and a function-local
-- constant initialised from a formal read X.  The right operand was lost.
-- Inlined and folded at compile time (`p1(-6)`, `p1(9)`), the elements
-- come back left first.
entity vhdl_return_elem_concat_array is
  port ( a : in integer range -1000 to 1000;
         i : in natural range 0 to 1;
         x0, x1, y0, y1, z1, f_o : out integer range -1000 to 1000 );
end entity;
architecture test of vhdl_return_elem_concat_array is
    function p1 (init : integer) return integer_vector is
    begin
        return init & integer_vector'(0 => -init);
    end function;
    function p2 (init : integer) return integer_vector is
        constant one : integer_vector(0 to 0) := (0 => -init);
    begin
        return init & one;
    end function;
    function p3 (init : integer) return integer_vector is
        variable r : integer_vector(0 to 1);
    begin
        r := init & integer_vector'(0 => -init);
        return r;
    end function;
    signal x, y, z : integer_vector(0 to 1);
    signal f : integer_vector(0 to 1) := (others => 0);
begin
    x <= p1(a); y <= p2(a); z <= p3(a);
    f <= p1(-6) when a > 0 else p1(9);   -- folded at compile time
    x0 <= x(0); x1 <= x(1); y0 <= y(0); y1 <= y(1); z1 <= z(1); f_o <= f(i);
end architecture;
