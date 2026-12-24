-- s is 'H' when a is '1', and is1(s) is then FALSE in VHDL ('H' /= '1'):
-- check_1 is always TRUE.  read_uhdm reads 'H' as 1, and inside is1 the
-- formal x compared equal to '1'.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_lh_formal_refused is port (a : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_lh_formal_refused is
  function is1 (x : std_ulogic) return boolean is
  begin
    return x = '1';
  end function;
  signal s : std_ulogic;
begin
  s <= 'H' when a = '1' else '0';
  check_1 <= not is1(s);
end;
