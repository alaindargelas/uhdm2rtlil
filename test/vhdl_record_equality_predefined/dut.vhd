-- The twin of vhdl_record_operator_overload_refused: `=` / `/=` between
-- two values of ONE record type are predefined (LRM 9.2.3) and are read,
-- field by field.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_record_equality_predefined is
  port (a, v, b, w : in std_logic; eq, ne : out boolean);
end;
architecture rtl of vhdl_record_equality_predefined is
  type r is record a : std_logic; v : std_logic; end record;
  signal c, d : r;
begin
  c <= (a => a, v => v);
  d <= (a => b, v => w);
  eq <= c = d;
  ne <= c /= d;
end;
