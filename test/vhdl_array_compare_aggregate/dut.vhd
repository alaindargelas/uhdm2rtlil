-- An array of vectors compared with a positional aggregate (#2137).  The
-- aggregate imported as a concatenation (element 0 at the MSB) while the
-- array keeps its lowest index at the LSB: `p = ("101", "010")` compared
-- reversed elements and `p = (b, a)` folded to constant true.  Both an
-- ascending and a descending array.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_array_compare_aggregate is
  port (a, b, c : in  std_logic_vector(2 downto 0);
        m1, m2  : out std_logic;     -- ascending  p
        m3, m4  : out std_logic);    -- descending q
end entity;

architecture rtl of vhdl_array_compare_aggregate is
  type up_t is array (0 to 1) of std_logic_vector(2 downto 0);
  type dn_t is array (1 downto 0) of std_logic_vector(2 downto 0);
  signal p : up_t;
  signal q : dn_t;
begin
  p <= (a, b);
  q <= (a, c);
  m1 <= '1' when p = ("101", c) else '0';
  m2 <= '1' when p /= (b, a) else '0';
  m3 <= '1' when q = (b, "011") else '0';
  m4 <= '1' when q = (c, a) else '0';
end architecture;
