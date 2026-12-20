-- A record ELEMENT whose value is a constant-folded call (#2334): the
-- field held the call's elements in the opposite order from the layout its
-- reads use (the record case of #2286).  An initial value, a concurrent
-- assignment and a positional record aggregate.
entity vhdl_record_elem_folded_call is
    port ( k : in integer range 0 to 3;
           a : in integer range -100 to 100;
           o1, o2, o3, o4 : out integer range -200 to 200 );
end entity;
architecture test of vhdl_record_elem_folded_call is
    type int_array is array (integer range <>) of integer;
    type rec_t is record
        value : int_array(0 to 3);
    end record;
    type rec2_t is record
        tag   : integer;
        value : int_array(0 to 3);
    end record;
    function init_words (n : natural) return int_array is
        variable v : int_array (0 to n - 1);
    begin
        for i in 0 to n - 1 loop
            v (i) := 10 * i + 1;
        end loop;
        return v;
    end function;
    signal r_fold : rec_t := (value => init_words (4));
    signal r_aggr : rec_t := (value => (1, 11, 21, 31));
    signal r_asg  : rec_t := (value => (0, 0, 0, 0));
    signal r_pos  : rec2_t := (0, (0, 0, 0, 0));
begin
    r_asg <= (value => init_words (4));
    r_pos <= (a, init_words (4));
    o1 <= r_fold.value (k) + a;
    o2 <= r_aggr.value (k) + a;
    o3 <= r_asg.value (k) + a;
    o4 <= r_pos.value (k) + r_pos.tag;
end architecture;
