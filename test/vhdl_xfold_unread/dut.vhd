-- Compile-time folds that come out X (#2305) but that nothing observable
-- reads: a dead signal, an unread constant, and the 'length of an X result.
-- The read is not refused, and o proves.
-- nvc 1.23.1: o = i.
entity vhdl_xfold_unread is
  port ( i : in integer range 0 to 7; o : out integer range 0 to 7 );
end entity;
architecture a of vhdl_xfold_unread is
  type iv is array (0 to 3) of integer;
  function f (n : integer) return integer is
  begin
    return bit'pos('1' ?= bit'val(n mod 2)) + 1;
  end function;
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
  constant unused : iv := tab(2);
  signal dead : integer;
begin
  dead <= f(-3) + i;
  o <= i + tab(1)'length - 4;
end architecture;
