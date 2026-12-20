-- A function folded at compile time that writes r(k)(m) on a local array
-- of integer arrays (nvc issue1274's init) is refused (#2320): the
-- evaluator took m as a BIT of row k, and the constant it initialises came
-- out wrong.  Its passing twin is vhdl_array_of_integer_vectors_select.
entity vhdl_array_of_arrays_fold_refused is
  port ( i : in natural range 0 to 3; j : in natural range 0 to 3; o : out integer );
end entity;
architecture beh of vhdl_array_of_arrays_fold_refused is
    type arr_t is array (natural range <>) of integer;
    type arr2_t is array (natural range <>) of arr_t;
    function init return arr2_t is
        variable r : arr2_t(0 to 3)(0 to 3);
    begin
        for k in r'range loop
            for m in 0 to 3 loop
                r(k)(m) := 4 * k + m;
            end loop;
        end loop;
        return r;
    end function;
    constant c : arr2_t(0 to 3)(0 to 3) := init;
    signal s : arr2_t(0 to 3)(0 to 3) := c;
begin
    o <= s(i)(j);
end architecture;
