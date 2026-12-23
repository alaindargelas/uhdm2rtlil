-- A call folded at compile time whose evaluation meets an operation the
-- evaluator does not model (`?=`) comes out X (#2305).  Read by an output
-- through an expression, the read is refused: it was an output resting on X.
-- nvc 1.23.1: f(-3) = 2, so o = i + 2.
entity vhdl_xfold_expr_refused is
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of vhdl_xfold_expr_refused is
  function f (n : integer) return integer is
  begin
    return bit'pos('1' ?= bit'val(n mod 2)) + 1;
  end function;
begin
  o <= f(-3) + i;
end architecture;
