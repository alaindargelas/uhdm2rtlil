-- The predefined ordering of two bit_vectors of different lengths is
-- lexicographic from the left element, a proper prefix ordering first
-- (nvc operator3): "00" < "000", "10" > "011".  Compared as unsigned
-- numbers the shorter operand was zero-extended at the left.
entity vhdl_bit_vector_ordering_lengths is
  port (y : in bit_vector(1 to 3);
        check_1, check_2, check_3, check_4, check_5 : out boolean);
end entity;
architecture test of vhdl_bit_vector_ordering_lengths is
begin
  check_1 <= "00" < y or y(1 to 2) /= "00";
  check_2 <= not (y <= "00") or y(1 to 2) /= "00";
  check_3 <= (y > "01") = (y(1 to 2) >= "01");
  check_4 <= ("1" > y) = (y(1) = '0');
  check_5 <= (y >= "011") = (y(1) = '1' or y(2 to 3) = "11");
end architecture;
