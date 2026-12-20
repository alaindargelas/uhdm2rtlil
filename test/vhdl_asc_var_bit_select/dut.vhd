-- A bit-select of a process variable with an ASCENDING bit_vector range
-- (`variable v : bit_vector(0 to 3)`, #2365) read the mirrored bit: the
-- variable's wire lost its range (only std_logic ranges were carried).  An
-- aggregate assignment, constant and dynamic reads and an element write,
-- beside a descending control.
entity vhdl_asc_var_bit_select is
  port ( x, z, w : in bit; i : in natural range 0 to 3;
         y0, y3, yi, yw : out bit; yd : out bit_vector(3 downto 0) );
end entity;
architecture a of vhdl_asc_var_bit_select is
begin
  process (x, z, w, i)
    variable v : bit_vector(0 to 3);
    variable d : bit_vector(3 downto 0);
  begin
    v := (x, '0', z, w);
    y0 <= v(0);
    y3 <= v(3);
    yi <= v(i);
    v(1) := x xor z;
    yw <= v(1);
    d := (x, z, w, not x);
    yd <= d;
  end process;
end architecture;
