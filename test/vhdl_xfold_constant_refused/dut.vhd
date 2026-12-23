-- A CONSTANT whose initialiser the compile-time evaluator cannot complete
-- (`?=`, #2305), read only inside the body of a function declared in the
-- architecture: every call of `look` reads the table.  Refused.
-- nvc 1.23.1: tab(2) = (0, 1, 0, 1), so o = look(i) + 3.
entity vhdl_xfold_constant_refused is
  port ( i : in integer range 0 to 3; o : out integer );
end entity;
architecture a of vhdl_xfold_constant_refused is
  type iv is array (0 to 3) of integer;
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
  constant t : iv := tab(2);
  function look (k : integer) return integer is
  begin
    return t(k);
  end function;
begin
  o <= look(i) + 3;
end architecture;
