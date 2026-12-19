-- An operator that ieee.math_complex declares on its record type `complex`
-- is a call of the library's function (chipsalliance/Surelog#4716).  Its
-- body is REAL arithmetic, which read_uhdm does not have: inlined, it read
-- as 64-bit integer cells with truncated real literals (o = x + 1, an
-- integer add).  Such a call must be refused (#2300).  Shape of Surelog's
-- VhdlLibraryRecordOperator; vhdl_complex_operator_real_const_refused is
-- the compile-time-constant twin.
library ieee;
use ieee.math_real.all;
use ieee.math_complex.all;
entity vhdl_complex_operator_real_refused is
  port (x : in real; o : out real);
end;
architecture rtl of vhdl_complex_operator_real_refused is
  constant a : complex := (1.0, 2.0);
  signal s : complex;
begin
  s <= a + complex'(x, 0.0);
  o <= s.re;
end;
