-- A constant function that assigns a whole local array (v := (...)) and
-- returns one element reads it by the array's declared bounds (1 to 4):
-- g(3) is 30.  It read the wrong element and the check folded to FALSE
-- (#2417, fixed in Surelog #4874).
entity vhdl_const_func_local_array_assign is
  port (x : in integer range -1000 to 1000;
        y3, y1 : out integer;
        hit : out boolean);
end entity;

architecture rtl of vhdl_const_func_local_array_assign is
  type A is array (1 to 4) of integer;
  function g (k : integer) return integer is
    variable v : A;
  begin
    v := (10, 20, 30, 40);
    return v(k);
  end function;
  constant C3 : integer := g(3);
begin
  y3 <= x + C3;
  y1 <= x - g(1);
  hit <= x = g(4);
end architecture;
