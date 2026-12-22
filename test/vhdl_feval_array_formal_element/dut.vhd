-- An element select of a CONSTRAINED array formal in a function folded at
-- compile time (#2344): `x(1)` with `x : ia3`, `ia3 is array (0 to 2) of
-- integer`, read BIT 1 of the formal, not element 1, so get1(k) was 0 and
-- rev(k) was (0, 0, 1).  Also a descending array type and an array of
-- bit_vector.  Every check is TRUE under nvc 1.23.1.  (Surelog folds some
-- such calls itself, also as bit selects, e.g. `dget(dk, 2) = 7` with a
-- constant `dk` to false: those forms are left out here.)
entity vhdl_feval_array_formal_element is
  port ( d : in integer range -1000 to 1000;
         ok1, ok2, ok3, ok4, ok5, ok6, ok7 : out boolean );
end entity;
architecture rtl of vhdl_feval_array_formal_element is
  type ia3 is array (0 to 2) of integer;
  type da3 is array (2 downto 0) of integer;
  type ba3 is array (1 to 3) of bit_vector(3 downto 0);
  function get1 (x : ia3) return integer is
  begin
    return x(1);
  end function;
  function get0 (x : ia3) return integer is
  begin
    return x(0);
  end function;
  function rev (x : ia3) return ia3 is
    variable rv : ia3;
  begin
    rv(0) := x(2); rv(1) := x(1); rv(2) := x(0);
    return rv;
  end function;
  function dget (x : da3; i : integer) return integer is
  begin
    return x(i);
  end function;
  function bget (x : ba3; i : integer) return bit_vector is
  begin
    return x(i);
  end function;
  constant k : ia3 := (1, 2, 3);
  constant bk : ba3 := (x"3", x"5", x"a");
  signal i1, i2 : integer;
  signal r1 : ia3;
begin
  i1 <= get1(k);          -- constant argument: folded at compile time
  r1 <= rev(k);
  i2 <= get1((1, d, 3));  -- run-time argument: inlined (control)
  ok1 <= i1 = 2;
  ok2 <= r1 = (3, 2, 1);
  ok3 <= i2 = d;
  ok4 <= get0(k) = 1 and get1(ia3'(4, 5, 6)) = 5;
  ok5 <= dget((2 => 1, 1 => 2, 0 => 3), 1) = 2;
  ok6 <= dget((2 => 1, 1 => 2, 0 => 3), 0) = 3;
  ok7 <= bget(bk, 3) = x"a";
end architecture;
