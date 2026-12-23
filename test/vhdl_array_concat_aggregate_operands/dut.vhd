-- `&` of aggregates assigned to an integer array in a process (#2428,
-- NvcRegress agg3.cob check_1).  An aggregate operand imported with its
-- left element at the MSB, where the array keeps it at the low end, so
-- `(6 => 7) & (6 => 2, 7 => 9)` read (7, 9, 2).  A named aggregate of no
-- other context runs ascending: its left element is the lowest key,
-- whatever the order of the choices.  An integer literal operand is one
-- element, as wide as the element (it was cut to 32 bits).
-- nvc runs every check TRUE.
entity vhdl_array_concat_aggregate_operands is
  port (a : in integer range 0 to 15;
        check_1, check_2, check_3, check_4, check_5 : out boolean);
end entity;
architecture rtl of vhdl_array_concat_aggregate_operands is
  type int_array is array (integer range <>) of integer;
begin
  process (all) is
    variable x : int_array(1 to 3) := (others => 5);
  begin
    x := (6 => 7) & (6 => 2, 7 => 9);
    check_1 <= x = (7, 2, 9);
    x := (a, 2) & (6 => 9);
    check_2 <= x(1) = a and x(2) = 2 and x(3) = 9;
    x := (7 => 2, 6 => a) & (5 => 9);
    check_3 <= x(1) = a and x(2) = 2 and x(3) = 9;
    x := 9 & (8 => 2, 7 => a);
    check_4 <= x(1) = 9 and x(2) = a and x(3) = 2;
    x := (-1 => 9, -2 => 2) & a;
    check_5 <= x(1) = 2 and x(2) = 9 and x(3) = a;
  end process;
end architecture;
