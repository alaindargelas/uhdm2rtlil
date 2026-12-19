-- A call of a generic subprogram instance with CONSTANT arguments is folded
-- at compile time, and the instance's VALUE generics read 0 there (#2198):
-- `function add1 is new adder generic map (t => integer, n => 1)` gave
-- add1(1) = 1, and a recursive factorial over a value generic `one` never
-- reached its base case.  The folded values feed an output through a
-- port-indexed table.
entity vhdl19_generic_fn_value_generic_const is
    port ( s : in integer range -1000 to 1000;
           k : in natural range 0 to 3;
           a_o, b_o : out integer );
end entity;
architecture test of vhdl19_generic_fn_value_generic_const is
    function adder generic (type t; function "+"(l, r : t) return t is <>; n : t) (x : t) return t is
    begin
        return x + n;
    end function;
    function add1 is new adder generic map (t => integer, n => 1);
    function fact generic (type t; function "*"(l, r : t) return t is <>;
                           function "-"(l, r : t) return t is <>;
                           function "<"(l, r : t) return boolean is <>; one : t) (n : t) return t is
    begin
        if n < one then return one; else return n * fact(n - one); end if;
    end function;
    function fact_int is new fact generic map (t => integer, one => 1);
    type table_t is array (0 to 3) of integer;
    constant tbl : table_t := (add1(1), add1(10), fact_int(4), fact_int(5));
begin
    a_o <= tbl(k) + s;
    b_o <= add1(s);
end architecture;
