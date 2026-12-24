-- s is 'L' when a is '1': s = '0' is then FALSE in VHDL.  read_uhdm reads
-- 'L' as 0, and the comparison held.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_l_refused is port (a : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_l_refused is
  signal s : std_ulogic;
begin
  s <= 'L' when a = '1' else '1';
  check_1 <= not (s = '0');
end;
