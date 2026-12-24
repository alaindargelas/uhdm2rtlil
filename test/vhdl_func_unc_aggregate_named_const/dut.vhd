-- An unconstrained constant given a call's NAMED aggregate (`constant d :
-- int_array := get_array` of `return (4 => 4, 3 => 3, 5 => 5)`) has the
-- range (3 to 5), which Surelog gives it since #4889 (before, it left the
-- bare unconstrained type and `d(3)` read one BIT of the value, #2430).
-- `e` is the descending form: a local of (6 downto 4) returned whole.
entity vhdl_func_unc_aggregate_named_const is
  port (a : in integer range -1000 to 1000;
        p : out integer; q : out integer; r : out integer; s : out integer);
end entity;

architecture rtl of vhdl_func_unc_aggregate_named_const is
  type int_array is array (integer range <>) of integer;
  function get_array return int_array is
  begin
    return (4 => 4, 3 => 3, 5 => 5);
  end function;
  function get_desc return int_array is
    variable v : int_array(6 downto 4);
  begin
    v := (6 => 60, 5 => 50, 4 => 40);
    return v;
  end function;
  constant d : int_array := get_array;
  constant e : int_array := get_desc;
begin
  p <= d(3) + a;
  q <= d(5) - a;
  r <= e(6) + e(4) + a;
  s <= d(d'left) * 100 + e(e'left) + a;
end architecture;
