-- A process VARIABLE of an array of integer arrays, written whole by one
-- `others` choice and then element by element, read back by `v(i)(j)` and
-- by row (nvc array2, #2320); and one of integer_vector filled by a
-- nested `others` (formerly test vhdl_array_of_arrays_var_select_refused).
entity vhdl_array_of_arrays_var_others_fill is
  port (k : in integer range 0 to 3;
        x : in integer range -8 to 7;
        j : in integer range 0 to 1;
        check_1, check_2, check_3, check_4 : out boolean);
end entity;
architecture test of vhdl_array_of_arrays_var_others_fill is
  type int_array is array (integer range <>) of integer;
  type int_array_Nx4 is array (integer range <>) of int_array(1 to 4);
  type MemBlockType is array (integer range <>) of integer_vector;
begin
  process (all) is
    variable a : int_array_Nx4(1 to 4);
    variable b : int_array(1 to 4);
  begin
    a := (others => (1, 2, 3, 4));
    b := a(k + 1);
    check_1 <= b = (1, 2, 3, 4) and a(k + 1)(3) = 3;
    a(2)(4) := x;
    check_2 <= a(2)(4) = x and a(2)(1) = 1 and a(3)(4) = 4;
    check_3 <= a(k + 1)(1) = 1 and a(k + 1)(2) = 2;
  end process;
  process (all)
    variable v : MemBlockType(1 to 4)(1 to 3);
  begin
    v := (others => (others => x));
    check_4 <= v(k + 1)(j + 2) = x and v(4)(1) = x;
  end process;
end architecture;
