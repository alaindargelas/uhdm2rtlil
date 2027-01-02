-- A concurrent assignment to an element with a non-static index is the
-- process of IEEE 1076-2019 11.6 (`process (i, d) begin y(i) <= d(i);
-- end process;`): element i takes the value, every other element holds
-- (#2594).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_cont_dyn_index_hold is
  port (i : in  integer range 0 to 3;
        d : in  std_logic_vector(3 downto 0);
        y : out std_logic_vector(3 downto 0));
end;
architecture rtl of vhdl_cont_dyn_index_hold is
begin
  y(i) <= d(i);
end;
