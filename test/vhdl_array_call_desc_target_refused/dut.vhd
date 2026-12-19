-- An array-valued call assigned to a DESCENDING array signal (#2286): the
-- value's elements would land reversed, silently.  Refused until the reader
-- has one element layout for array values.  (An ascending target and a
-- plain aggregate are read: vhdl_return_elem_concat_array,
-- vhdl_array_value_layout.)
entity vhdl_array_call_desc_target_refused is
  port ( a : in integer range -1000 to 1000; i : in natural range 0 to 1;
         k_o : out integer range -1000 to 1000 );
end entity;
architecture test of vhdl_array_call_desc_target_refused is
    function q (init : integer) return integer_vector is
    begin
        return init & integer_vector'(0 => -init);
    end function;
    signal sk : integer_vector(1 downto 0);
begin
    sk <= q(a);
    k_o <= sk(1 - i);
end architecture;
