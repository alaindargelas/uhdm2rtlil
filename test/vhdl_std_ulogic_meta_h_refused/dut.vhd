-- a = 'H' is FALSE in VHDL for a = '1'; read_uhdm reads 'H' as 1, and the
-- comparison held.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_h_refused is port (a : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_h_refused is
begin
  check_1 <= not (a = 'H' and a = '1');
end;
