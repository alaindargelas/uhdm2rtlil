-- A slice of a STRING local written in a compile-time evaluated function
-- (#2420, the shape of nvc null3's encode): `r(2 to 2) := ...` wrote one
-- bit at raw bit index 2 instead of the second 8-bit character.
entity vhdl_eval_string_slice is
  port (o : out string(1 to 4));
end;

architecture rtl of vhdl_eval_string_slice is
  type t is (apple, banana, cherry);
  function encode (d : t) return string is
  begin
    return (1 => character'val(t'pos(d) + 65));
  end function;
  function encode3 (a, b, c : t) return string is
    variable r : string(1 to 4) := "....";
  begin
    r(1 to 1) := encode(a);
    r(2 to 2) := encode(b);
    r(4 to 4) := encode(c);
    return r;
  end function;
  constant s : string(1 to 4) := encode3(banana, cherry, apple);
begin
  o <= s;
end;
