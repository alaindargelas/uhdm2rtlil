-- A positional aggregate whose elements are arrays (#2441), one element
-- computed through REAL values (#2321): both are handled at the head of
-- import_operation.
library ieee;
use ieee.math_real.all;
entity vhdl_real_in_array_elem_aggregate is
  generic (N : positive := 20);
  port (s : in integer; x : out integer_vector(1 to 4); y : out integer_vector(1 to 3));
end;
architecture rtl of vhdl_real_in_array_elem_aggregate is
  constant B : integer := integer(ceil(log2(real(N))));
  signal v : integer_vector(1 to 2);
begin
  v <= (B, s);
  x <= (integer_vector'(integer(ceil(log2(real(N)))), s), integer_vector'(3, B * 2));
  y <= (v, integer(real(N) / 4.0));
end;
