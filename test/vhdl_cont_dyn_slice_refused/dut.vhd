-- A concurrent assignment to a slice with non-static bounds is not lowered:
-- refused by name instead of leaving y undriven (#2594).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_cont_dyn_slice_refused is
  port (i : in  integer range 0 to 2;
        d : in  std_logic_vector(1 downto 0);
        y : out std_logic_vector(3 downto 0));
end;
architecture rtl of vhdl_cont_dyn_slice_refused is
begin
  y(i + 1 downto i) <= d;
end;
