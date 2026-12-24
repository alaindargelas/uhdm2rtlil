-- a = 'X' is FALSE in VHDL for a driven a; in read_uhdm's 1-bit std_ulogic
-- 'X' is x, and the comparison is neither.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_compare_refused is port (a : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_compare_refused is
begin
  check_1 <= not (a = 'X');
end;
