-- #2376: the result of `pick` is (1 to 4) when s = '1' (std_logic_1164's
-- `not`) and (3 downto 0) otherwise (the formal itself), so pick(x, s)(1)
-- is a different bit of the value in each case -- known only at run
-- time.  Refused; vhdl_func_unconstrained_result_select is the twin whose
-- returns agree.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_result_range_mixed_refused is
  port (x : in std_logic_vector(3 downto 0);
        s : in std_logic;
        o : out std_logic);
end entity;
architecture rtl of vhdl_func_result_range_mixed_refused is
  function pick (v : std_logic_vector(3 downto 0); c : std_logic) return std_logic_vector is
  begin
    if c = '1' then
      return not v;
    end if;
    return v;
  end function;
begin
  o <= pick(x, s)(1);
end architecture;
