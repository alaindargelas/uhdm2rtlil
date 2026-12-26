-- An enumeration-indexed array local passed to an unconstrained formal in a
-- function evaluated at compile time (#2424, nvc null3): `ta(apple downto
-- banana)` is a NULL range, so x'length is 0; `ta(apple to cherry)` is 3.
entity vhdl_func_null_range_formal is
  port (a, b : in bit_vector(3 downto 0); y, z, w : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_func_null_range_formal is
  type t is (apple, banana, cherry);
  type ta is array (t range <>) of integer;
  function len (x : ta) return integer is
  begin
    return x'length;
  end function;
  function f (k : integer) return integer is
    variable n : ta(apple downto banana);
    variable m : ta(apple to cherry);
  begin
    if k = 0 then return len(n); else return len(m); end if;
  end function;
begin
  y <= a when f(0) = 0 else b;
  z <= a when f(1) = 3 else b;
  w <= a when f(0) = 2 else b;   -- the null range is not 2 elements
end architecture;
