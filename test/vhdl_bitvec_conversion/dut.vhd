-- #2187: a conversion to the unconstrained bit_vector keeps every bit.
entity vhdl_bitvec_conversion is
  port (bv  : in  bit_vector(1 to 3);
        a_o : out bit_vector(1 to 3);
        b_o : out bit_vector(3 downto 0));
end entity;
architecture test of vhdl_bitvec_conversion is
  signal s : bit_vector(1 to 3);
begin
  s <= bv;
  a_o <= bit_vector(s);
  b_o <= bit_vector(s) & bv(2);
end architecture;
