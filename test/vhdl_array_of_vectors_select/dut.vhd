-- s(i)(j) on a VHDL array of bit_vector is a BIT select: the passing twin of
-- vhdl_array_of_arrays_var_select_refused (#2320), whose element is an array of
-- integers.
entity vhdl_array_of_vectors_select is
  port ( d : in bit_vector(7 downto 0); i : in integer range 0 to 3; j : in integer range 0 to 7;
         o : out bit );
end entity;
architecture test of vhdl_array_of_vectors_select is
    type rows_t is array (integer range <>) of bit_vector(7 downto 0);
    signal s : rows_t(0 to 3);
begin
    s(0) <= d; s(1) <= not d; s(2) <= d(3 downto 0) & d(7 downto 4); s(3) <= d xor x"5A";
    o <= s(i)(j);
end architecture;
