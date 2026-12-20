-- s(i)(j) on a VHDL array whose element is an array of INTEGERS (#2320):
-- the reader took j as a BIT of s(i) and read one bit of an integer.
-- Refused until the inner geometry is followed.  Its passing twin,
-- vhdl_array_of_vectors_select, reads s(i)(j) as the bit it is on an array
-- of bit_vector.
entity vhdl_array_of_arrays_select_refused is
  port ( a : in integer range -100 to 100; i : in integer range 1 to 4; j : in integer range 1 to 3;
         o : out integer range -100 to 100 );
end entity;
architecture test of vhdl_array_of_arrays_select_refused is
    type MemBlockType is array (integer range <>) of integer_vector;
    signal s : MemBlockType(1 to 4)(1 to 3);
begin
    s <= (others => (others => a));
    o <= s(i)(j);
end architecture;
