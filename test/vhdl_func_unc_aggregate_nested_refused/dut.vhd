-- An unconstrained constant given a call's NAMED aggregate (`constant d :
-- int_array := get_array` of `return (4 => 4, 3 => 3, 5 => 5)`) has the
-- range (3 to 5).  Surelog leaves it the bare unconstrained type (it
-- constrains the positional form), so `d(3)` read one BIT of the value: 0
-- where nvc gives 3.  Refused by name until Surelog gives the range (#2430).
-- The twin that reads is vhdl_func_unc_aggregate_nested.
entity vhdl_func_unc_aggregate_nested_refused is
  port (a : in integer range -1000 to 1000; p : out integer);
end entity;

architecture rtl of vhdl_func_unc_aggregate_nested_refused is
  type int_array is array (integer range <>) of integer;
  function get_array return int_array is
  begin
    return (4 => 4, 3 => 3, 5 => 5);
  end function;
  constant d : int_array := get_array;
begin
  p <= d(3) + a;
end architecture;
