-- TIME'low / TIME'high and a literal at the int64 bound.  TIME is a 64-bit
-- integer of femtoseconds; since Surelog folds TIME in fs (#4805), these
-- comparisons reach the reader, which neither modelled the attributes nor
-- accepted 9223372036854775807 fs (GhdlGna issue3033 ranges, check_9).
entity vhdl_time_bounds is
  port (a, b : in  bit;
        y1, y2, y3, y4 : out bit);
end entity;

architecture rtl of vhdl_time_bounds is
  constant lo_ok : boolean := time'low <= -9223372036854775807 fs;
  constant hi_ok : boolean := time'high >= 9223372036854775807 fs;
begin
  y1 <= a when lo_ok else b;
  y2 <= b when hi_ok else a;
  y3 <= a when time'high > 1 hr else b;
  y4 <= a and b when time'left < 0 fs and time'right > 0 fs else '0';
end architecture;
