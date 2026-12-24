-- A case choice 'X' on a std_ulogic matches only 'X' in VHDL: from a 0/1
-- port it never does, so check_1 is TRUE.  Read as x, the choice became a
-- don't-care bit of the RTLIL case and matched every value.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_case_refused is port (s : in std_ulogic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_case_refused is
begin
  process (all) is
  begin
    case s is
      when 'X' => check_1 <= false;
      when others => check_1 <= true;
    end case;
  end process;
end;
