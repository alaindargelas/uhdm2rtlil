-- s starts at '0' but has two drivers: when a /= b, std_logic's resolution
-- makes it 'X', and check_1 is FALSE.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_resolved_refused is port (a, b : in std_logic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_resolved_refused is
  signal s : std_logic := '0';
begin
  s <= a;
  s <= b;
  check_1 <= not (s = 'X');
end;
