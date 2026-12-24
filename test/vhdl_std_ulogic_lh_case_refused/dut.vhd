-- s is 'H' when a is '1': the choice '1' does not match it in VHDL, and
-- check_1 is TRUE.  read_uhdm reads 'H' as 1.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_lh_case_refused is port (a : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_lh_case_refused is
  signal s : std_ulogic;
begin
  s <= 'H' when a = '1' else '0';
  process (s) begin
    case s is
      when '1' => check_1 <= false;
      when others => check_1 <= true;
    end case;
  end process;
end;
