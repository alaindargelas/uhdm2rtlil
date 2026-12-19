-- `rv(2 to 3) := (others => p)` into an array variable is refused (#2288).
entity vhdl_func_array_local_slice_others_refused is
  port (a : in integer range -100 to 100; o : out integer);
end entity;
architecture x of vhdl_func_array_local_slice_others_refused is
  function f(p : integer) return integer is
    variable rv : integer_vector(1 to 4) := (others => 0);
  begin
    rv(2 to 3) := (others => p);
    return rv(2) + rv(3);
  end function;
begin
  o <= f(a);
end architecture;
