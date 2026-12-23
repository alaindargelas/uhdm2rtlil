-- A REAL value that is not a compile-time constant -- the conversion
-- real(x) of an input port, scaled by a REAL constant -- has no bit-vector
-- form.  Surelog folds the product to "0.000000" (x taken as 0), and read as
-- an integer it gave y = 0 for every x.  The read fails, since the design
-- reads what it computes (#2321, #2313).
library ieee;
use ieee.math_real.all;
entity vhdl_real_runtime_refused is
  port (x : in integer range 0 to 15; y : out integer);
end;
architecture rtl of vhdl_real_runtime_refused is
  constant r : real := 1.5;
begin
  y <= integer(real(x) * r);
end;
