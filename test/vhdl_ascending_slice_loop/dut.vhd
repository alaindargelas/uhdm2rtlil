-- #2383: two selects of an ASCENDING vector, where element 0 is the MSB.
--  * a slice read of a variable's in-flight value, d1(0 to 3) after a
--    write to it, took bits [3:0] instead of [15:12] (the zero-based
--    ascending range was not mapped);
--  * a bit-select write in a loop, y(i) <= .., wrote y(15 - i) when the
--    port's type is not a logic_typespec (a VHDL bit_vector).
entity vhdl_ascending_slice_loop is
  port (a : in bit_vector(0 to 3);
        b : in bit_vector(0 to 3);
        y : out bit_vector(0 to 15));
end;

architecture rtl of vhdl_ascending_slice_loop is
begin
  process (all)
    variable d1 : bit_vector(0 to 15);
  begin
    d1 := (others => '0');
    d1(0 to 3) := a;
    d1(12 to 15) := b;
    d1(8 to 11) := d1(0 to 3);       -- a
    d1(0 to 3) := d1(4 to 7) xor a;  -- 0000 xor a
    d1(4 to 7) := d1(12 to 15);      -- b
    for i in 0 to 15 loop
      y(i) <= d1(i);
    end loop;
  end process;
end;
