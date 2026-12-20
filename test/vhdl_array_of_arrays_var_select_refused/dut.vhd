-- v(i)(j) on a VHDL array VARIABLE whose element is an array of INTEGERS
-- (#2320): refused, its geometry is not followed for a variable yet.  Its
-- passing twin, vhdl_array_of_integer_vectors_select, reads and writes the
-- same shape on a SIGNAL.
entity vhdl_array_of_arrays_var_select_refused is
  port ( a : in integer range -100 to 100; i : in integer range 1 to 4; j : in integer range 1 to 3;
         o : out integer range -100 to 100 );
end entity;
architecture test of vhdl_array_of_arrays_var_select_refused is
    type MemBlockType is array (integer range <>) of integer_vector;
begin
    process (all)
      variable v : MemBlockType(1 to 4)(1 to 3);
    begin
      v := (others => (others => a));
      o <= v(i)(j);
    end process;
end architecture;
