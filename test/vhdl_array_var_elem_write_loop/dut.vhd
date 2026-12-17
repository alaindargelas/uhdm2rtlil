-- A loop writing the ELEMENTS of a process array variable whose element is a
-- vector (`w(i) := a(8*i + 7 downto 8*i)`): each write must store the whole
-- element.  Every write stored ONE bit, bit i of the flat variable, so the
-- elements read back as garbage (NvcUnit issue324).  Both index directions.
entity vhdl_array_var_elem_write_loop is
  generic (W : integer := 8);
  port (a : in  bit_vector(4*W-1 downto 0);
        y : out bit_vector(4*W-1 downto 0);
        z : out bit_vector(4*W-1 downto 0));
end vhdl_array_var_elem_write_loop;

architecture rtl of vhdl_array_var_elem_write_loop is
  type word_vector is array (integer range <>) of bit_vector(W-1 downto 0);
begin
  up : process (a)
    variable v : word_vector(0 to 3);
  begin
    for i in v'range loop
      v(i) := a((i+1)*W-1 downto i*W);
    end loop;
    y <= v(1) & v(3) & v(0) & v(2);
  end process;

  down : process (a)
    variable v : word_vector(3 downto 0);
  begin
    for i in v'range loop
      v(i) := a((i+1)*W-1 downto i*W) xor x"5A";
    end loop;
    z <= v(2) & v(0) & v(3) & v(1);
  end process;
end rtl;
