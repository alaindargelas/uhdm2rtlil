-- Each iteration of a for-generate is its own driver of a resolved signal
-- declared outside it.  nvc 1.23.1: s resolves '0' with '1' to 'X', and
-- check_1 is FALSE.  Main skipped drivers from a generate scope, kept one
-- of them, and proved check_1 TRUE.  Refused (#2211).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_generate_drivers_refused is
  port (check_1 : out boolean);
end;
architecture a of vhdl_resolved_generate_drivers_refused is
  signal s : std_logic := '0';
begin
  g: for i in 0 to 1 generate
    s <= '0' when i = 0 else '1';
  end generate;
  check_1 <= not (s = 'X');
end;
