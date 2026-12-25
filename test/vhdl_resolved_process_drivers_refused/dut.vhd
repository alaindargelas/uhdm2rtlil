-- Two processes assigning one resolved std_logic signal are two drivers.
-- nvc 1.23.1: for a = '0', b = '1', s resolves to 'X'.  Main kept one
-- driver and read y = b.  Refused (#2211).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_process_drivers_refused is
  port (a, b : in std_logic; y : out std_logic);
end;
architecture a of vhdl_resolved_process_drivers_refused is
  signal s : std_logic;
begin
  p1: process (a) begin s <= a; end process;
  p2: process (b) begin s <= b; end process;
  y <= s;
end;
