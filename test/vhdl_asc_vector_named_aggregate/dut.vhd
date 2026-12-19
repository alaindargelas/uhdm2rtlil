-- A named-choice aggregate for an ASCENDING vector: its left index is the
-- MSB (#2297).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_asc_vector_named_aggregate_sub is
  port (a : in std_logic_vector(0 to 3); y : out std_logic_vector(0 to 3));
end entity;
architecture rtl of vhdl_asc_vector_named_aggregate_sub is
begin
  y <= a;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_asc_vector_named_aggregate is
  port (n : in std_logic_vector(3 downto 0);
        c1, c2, c3, c4, c5 : out boolean;
        o1 : out std_logic_vector(0 to 3));
end entity;
architecture rtl of vhdl_asc_vector_named_aggregate is
  signal wa, wp : std_logic_vector(0 to 3);
  signal wr : std_logic_vector(2 to 7);
  signal wd : std_logic_vector(3 downto 0);
  constant k : std_logic_vector(0 to 3) := (1 => '1', others => '0');
begin
  -- a signal target
  wa <= (1 => n(3), others => '0');
  c1 <= wa = ('0' & n(3) & "00");
  -- a constant
  c2 <= k = "0100";
  -- a range choice on a range that does not start at 0
  wr <= (3 to 4 => n(2), 7 => '1', others => '0');
  c3 <= wr = ('0' & n(2) & n(2) & "001");
  -- a port actual
  u : entity work.vhdl_asc_vector_named_aggregate_sub
    port map (a => (0 => n(1), others => '0'), y => wp);
  c4 <= wp = (n(1) & "000");
  -- descending control
  wd <= (1 => n(0), others => '0');
  c5 <= wd = ("00" & n(0) & '0');
  o1 <= wa;
end architecture;
