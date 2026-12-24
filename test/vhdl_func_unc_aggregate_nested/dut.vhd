-- A function returning an unconstrained array AGGREGATE whole (`return (4
-- => 4, 3 => 3, 5 => 5)`, `return (3, 4, 5)`) folded at elaboration.  Its
-- value is laid out the reader's way, the left element on top, and a call
-- NESTED in another folded body read it that way while the evaluator keeps
-- an array local with its lowest index low: `x := get_array` gave x(1) = 5,
-- and a function-local `constant x : int_array(1 to 3) := get_array` read
-- x(1) as BIT 1 of the value (#2430).  `pass` hands a nested result on by
-- `return get_array`.  nvc: third = fourth = 305, fifth = 345, e = 35.
entity vhdl_func_unc_aggregate_nested is
  port (a : in  integer range -1000 to 1000;
        i : in  integer range 0 to 2;
        y6, y7, y8, y9, ye, yc : out integer);
end entity;

architecture rtl of vhdl_func_unc_aggregate_nested is
  type int_array is array (integer range <>) of integer;
  type nat_array is array (natural range <>) of integer;
  function get_array return int_array is
  begin
    return (4 => 4, 3 => 3, 5 => 5);
  end function;
  function get_pos return nat_array is
  begin
    return (3, 4, 5);
  end function;
  function pass return int_array is
  begin
    return get_array;
  end function;
  function third return integer is
    constant x : int_array(1 to 3) := get_array;
  begin
    return x(1) * 100 + x(3);
  end function;
  function fourth return integer is
    variable x : int_array(1 to 3);
  begin
    x := pass;
    return x(1) * 100 + x(3);
  end function;
  function fifth return integer is
    variable x : int_array(1 to 3);
  begin
    x := (7, 8, 9);
    x := get_array;
    return x(1) * 100 + x(2) * 10 + x(3);
  end function;
  function sixth return integer is
    variable x : nat_array(1 to 3);
  begin
    x := get_pos;
    return x(1) * 100 + x(3);
  end function;
  constant c : int_array(1 to 3) := pass;
  constant e : int_array(0 to 2) := get_array;
begin
  y6 <= third + a;
  y7 <= fourth + a;
  y8 <= fifth + a;
  y9 <= sixth + a;
  ye <= e(0) * 10 + e(2) + a;
  yc <= c(i + 1) + a;
end architecture;
