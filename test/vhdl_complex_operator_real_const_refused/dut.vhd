-- The compile-time twin of vhdl_complex_operator_real_refused: a
-- math_complex operator (a call of the library's function since
-- chipsalliance/Surelog#4716) whose value folds to a constant.  The reader's
-- evaluator has no real arithmetic either: `c.re > 1.5` with c = a + a =
-- (2.0, 4.0) read false.  Refused (#2300).
library ieee;
use ieee.math_real.all;
use ieee.math_complex.all;
entity vhdl_complex_operator_real_const_refused is
  port (o : out boolean);
end;
architecture rtl of vhdl_complex_operator_real_const_refused is
  constant a : complex := (1.0, 2.0);
  constant c : complex := a + a;
begin
  o <= c.re > 1.5;
end;
