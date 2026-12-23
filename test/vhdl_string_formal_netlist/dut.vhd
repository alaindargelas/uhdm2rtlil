-- An unconstrained STRING formal of a function inlined as a netlist (the
-- actual depends on an input): as many characters as the actual, indexed 1
-- to n for a concatenation.  Measured from its type it was one bit and
-- `for i in 1 to x'length` could not be unrolled (nvc concat5).
entity vhdl_string_formal_netlist is
  port (a : in character;
        check_1, check_2, check_3, check_4 : out boolean);
end entity;
architecture test of vhdl_string_formal_netlist is
  function count_as(x : string) return integer is
    variable r : integer := 0;
  begin
    for i in 1 to x'length loop
      if x(i) = 'a' then
        r := r + 1;
      end if;
    end loop;
    return r;
  end function;
  function first(x : string) return character is
  begin
    return x(x'left);
  end function;
  function last(x : string) return character is
  begin
    return x(x'right);
  end function;
  function len(x : string) return integer is
  begin
    return x'length;
  end function;
begin
  check_1 <= (count_as(a & "aba") = 3) = (a = 'a');
  check_2 <= first(a & "xy") = a;
  check_3 <= last("xy" & a) = a;
  check_4 <= len("xy" & a & a) = 4;
end architecture;
