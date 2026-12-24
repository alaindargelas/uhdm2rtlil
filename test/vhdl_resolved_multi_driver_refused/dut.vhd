-- Two concurrent drivers of a resolved std_logic signal.  nvc 1.23.1: for
-- en = '1', d = '0' the resolution of '0' and 'H' is '0'; main read 1 (it
-- kept the 'H' driver only).  With `s <= 'L'; s <= 'H';` nvc gives 'W' and
-- main read 0.  Refused (#2211).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_multi_driver_refused is
  port (en, d : in std_logic; y : out std_logic);
end;
architecture a of vhdl_resolved_multi_driver_refused is
  signal s : std_logic;
begin
  s <= d when en = '1' else 'Z';
  s <= 'H';
  y <= s;
end;
