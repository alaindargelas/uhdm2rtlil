-- An attribute read_uhdm cannot evaluate, read by the design: refused by
-- name, where it used to import as an EMPTY value and the comparison read
-- as a silent constant.  `rs'left = 20.0` of an exact REAL subtype folds
-- since Surelog #5015 (test/vhdl_real_subtype_attr); a bound that is only
-- APPROXIMATE (log2 of a value that is not a power of two is not specified
-- bit for bit) compared with a literal at its last digits cannot be folded, and is refused.
-- Passing twin: vhdl_attr_range_string_formal.
library ieee;
use ieee.math_real.all;

entity vhdl_attr_unsupported_refused is
  port (a : in  bit;
        y : out bit);
end entity;

architecture rtl of vhdl_attr_unsupported_refused is
  subtype rq is real range 0.0 to log2(3.0);
begin
  y <= a when rq'high = 1.584962500721156 else not a;
end architecture;
