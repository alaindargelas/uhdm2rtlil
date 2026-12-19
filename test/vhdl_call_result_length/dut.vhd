-- 'length of a function call's RESULT (#2280, nvc gtype1): `mk(3, a)'length`
-- was not evaluated.  mk returns a local constant ranged and valued by its
-- formals (`constant rv : integer_vector(0 to size - 1) := (others =>
-- init)`), which also needed measuring per call.
entity vhdl_call_result_length is
  port ( a : in integer range -1000 to 1000;
         o : out integer range -1000 to 1000 );
end entity;
architecture test of vhdl_call_result_length is
    function mk (size : natural; init : integer) return integer_vector is
        constant rv : integer_vector(0 to size - 1) := (others => init);
    begin
        return rv;
    end function;
begin
    o <= a when mk(3, a)'length = 3 and mk(5, 0)'length = 5 else -a;
end architecture;
