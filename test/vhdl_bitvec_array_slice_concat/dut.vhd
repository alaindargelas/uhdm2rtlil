-- v(1 to 3) & element on a variable that is an array of bit_vector shifts
-- the elements down and appends the new one at the right (#2383; the
-- element operand of the concatenation was a 1-bit '1' before Surelog
-- #4795, and the last element read wrong).
entity vhdl_bitvec_array_slice_concat is
  port (a  : in  bit_vector(31 downto 0);
        e  : in  bit_vector(7 downto 0);
        y0, y1, y2, y3, old0 : out bit_vector(7 downto 0));
end entity;

architecture rtl of vhdl_bitvec_array_slice_concat is
begin
  process (all)
    type bva is array (natural range <>) of bit_vector;
    variable v : bva(0 to 3)(7 downto 0);
  begin
    v := (a(31 downto 24), a(23 downto 16), a(15 downto 8), a(7 downto 0));
    old0 <= v(0);
    v := v(1 to 3) & e;
    y0 <= v(0); y1 <= v(1); y2 <= v(2); y3 <= v(3);
  end process;
end architecture;
