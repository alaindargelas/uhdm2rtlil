-- `??` (LRM 9.2.9) is TRUE only for '1' and 'H': a std_ulogic metavalue
-- gives FALSE.  read_uhdm keeps 'U', 'X', 'W', '-' as x and 'Z' as z, and
-- the reduction left that x as the condition.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_condition_operator_metavalue is port (a : in std_ulogic; check_1, check_2, check_3, check_4 : out boolean); end;
architecture rtl of vhdl_condition_operator_metavalue is
  constant cx : std_ulogic := 'X';
  constant cz : std_ulogic := 'Z';
  constant cu : std_ulogic := 'U';
begin
  process (all) is
  begin
    check_1 <= true; check_2 <= true; check_3 <= true;
    if ?? cx then check_1 <= false; end if;
    if ?? cz then check_2 <= false; end if;
    if ?? cu then check_3 <= false; end if;
    check_4 <= (?? a) = (a = '1');
  end process;
end;
