-- A function-local array constant concatenated whole in a call FOLDED at
-- compile time (#2286): the evaluator's layout and the folded result's
-- disagree, and p2(9) read (0, 9).  Refused until one layout lands.  The same
-- function INLINED reads (vhdl_return_elem_concat_array).
entity vhdl_folded_local_array_concat_refused is
  port ( a : in integer range -1000 to 1000; i : in natural range 0 to 1;
         f_o : out integer range -1000 to 1000 );
end entity;
architecture test of vhdl_folded_local_array_concat_refused is
    function p2 (init : integer) return integer_vector is
        constant one : integer_vector(0 to 0) := (0 => -init);
    begin
        return init & one;
    end function;
    signal f : integer_vector(0 to 1) := (others => 0);
begin
    f <= p2(9);
    f_o <= f(i);
end architecture;
