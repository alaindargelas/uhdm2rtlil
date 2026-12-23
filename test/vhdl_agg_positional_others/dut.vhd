-- A positional aggregate with an `others` choice (GhdlVests tc2458):
-- `(p, q, others => r)` puts p and q in the first two elements and r in
-- the rest.  The `others` fill branch skipped aggregates with index keys
-- but not ones with POSITIONAL elements, so r filled every element and
-- p and q were dropped.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_agg_positional_others is
  port (p, q, r : in integer range 0 to 15;
        a, b, c : in std_logic_vector(3 downto 0);
        w1, w2, w3, w4, d4, d3, d1, s1, s2, s3 : out integer range 0 to 15;
        v0, v1, v2 : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_agg_positional_others is
  type ia is array (integer range <>) of integer range 0 to 15;
  type sa is array (natural range <>) of std_logic_vector(3 downto 0);
  signal sg : ia(1 to 3);
begin
  process (all)
    variable w : ia(1 to 4);
    variable d : ia(4 downto 1);
    variable v : sa(0 to 2);
  begin
    w := (p, q, others => r);
    d := (p, q, others => r);
    v := (a, others => b);
    w1 <= w(1); w2 <= w(2); w3 <= w(3); w4 <= w(4);
    d4 <= d(4); d3 <= d(3); d1 <= d(1);
    v0 <= v(0); v1 <= v(1); v2 <= v(2) xor c;
  end process;
  sg <= (r, others => q);
  s1 <= sg(1); s2 <= sg(2); s3 <= sg(3);
end architecture;
