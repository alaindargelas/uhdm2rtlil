-- #2226: a function-local constant / variable sized and initialised from
-- the function's formals, returned through an unconstrained array type.
entity vhdl_func_local_from_formals is
  port (a  : in  integer range -1000 to 1000;
        b  : in  integer range -1000 to 1000;
        o0 : out integer range -1000 to 1000;
        o1 : out integer range -1000 to 1000;
        o2 : out integer range -1000 to 1000;
        p0 : out integer range -2000 to 2000;
        p1 : out integer range -2000 to 2000;
        eq : out boolean);
end entity;

architecture x of vhdl_func_local_from_formals is
  type myarray is array (natural range <>) of integer;

  function create_rt (size : natural; init : integer) return myarray is
    constant rv : myarray(25 to 25 + size - 1) := (others => init);
  begin
    return rv;
  end function;

  function pair (size : natural; init, step : integer) return myarray is
    variable rv : myarray(0 to size - 1) := (others => init);
  begin
    rv(1) := init + step;
    return rv;
  end function;
begin
  process (a, b) is
    variable v3 : myarray(25 to 27);
    variable v2 : myarray(0 to 1);
  begin
    v3 := create_rt(3, a);
    v2 := pair(2, a, b);
    o0 <= v3(25);
    o1 <= v3(26);
    o2 <= v3(27);
    p0 <= v2(0);
    p1 <= v2(1);
    eq <= v3 = (b, b, b);
  end process;
end architecture;
