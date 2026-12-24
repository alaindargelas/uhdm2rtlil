-- #2441: a positional aggregate whose elements are arrays (LRM 9.3.3.3),
-- assigned to an integer_vector variable: qualified and nested aggregate
-- elements, array elements mixed with scalar ones, descending targets and
-- elements.
entity vhdl_array_elem_aggregate is
  port (s : in integer range -1000 to 1000;
        check_1, check_2, check_3, check_4, check_5, check_6, check_7 : out boolean);
end entity;
architecture test of vhdl_array_elem_aggregate is
begin
  process (all) is
    variable x : integer_vector(1 to 4);
    variable z : integer_vector(4 downto 1);
    variable y : integer_vector(1 to 2);
    variable w : integer_vector(2 downto 1);
  begin
    x := (integer_vector'(1, s), integer_vector'(3, 4));
    check_1 <= x(1) = 1 and x(2) = s and x(3) = 3 and x(4) = 4;
    y := (s, 7);
    x := (y, 9, 8);
    check_2 <= x(1) = s and x(2) = 7 and x(3) = 9 and x(4) = 8;
    x := (9, s, (1, 2));
    check_3 <= x(1) = 9 and x(2) = s and x(3) = 1 and x(4) = 2;
    z := (y, 9, 8);
    check_4 <= z(4) = s and z(3) = 7 and z(2) = 9 and z(1) = 8;
    w := (5, s);
    x := (w, 9, 8);
    check_5 <= x(1) = 5 and x(2) = s and x(3) = 9 and x(4) = 8;
    z := (6, w, -3);
    check_6 <= z(4) = 6 and z(3) = 5 and z(2) = s and z(1) = -3;
    x := (s, 2, 3, 4);
    check_7 <= x = (s, 2, 3, 4) and x(1) = s;
  end process;
end architecture;
