-- A function returning an UNCONSTRAINED integer_vector, called with
-- CONSTANT arguments, is evaluated at compile time (#2269, Vhdl2019Cob
-- issue1460).  Its local `integer_vector(1 to n) := (others => v)` was not
-- folded (the evaluator had no aggregate) and the result was clamped to the
-- one element the unconstrained return type measures: c read all zeros.
entity vhdl_func_others_unconstrained_const is
  port ( i : in natural range 0 to 2;
         a : in integer range -100 to 100;
         y, z : out integer );
end entity;
architecture rtl of vhdl_func_others_unconstrained_const is
  function fill(n : natural; v : integer) return integer_vector is
    variable r : integer_vector(1 to n) := (others => v);
  begin
    return r;
  end function;
  function ramp(n : natural; v : integer) return integer_vector is
    variable r : integer_vector(1 to n) := (others => v);
  begin
    for k in 2 to n loop
      r(k) := r(k - 1) + 10;
    end loop;
    return r;
  end function;
  constant c : integer_vector(1 to 3) := fill(3, 42);
  constant d : integer_vector(1 to 3) := ramp(3, 5);
begin
  y <= c(i + 1) + a;
  z <= d(i + 1) + a;
end architecture;
