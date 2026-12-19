-- An aggregate with named choices as a port actual takes the formal's
-- subtype (#2268).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_port_actual_named_aggregate_sub is
  port (a : in std_logic_vector(3 downto 0); y : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of vhdl_port_actual_named_aggregate_sub is
begin
  y <= a;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_port_actual_named_aggregate_hi is
  port (a : in std_logic_vector(7 downto 4); y : out std_logic_vector(7 downto 4));
end entity;
architecture rtl of vhdl_port_actual_named_aggregate_hi is
begin
  y <= a;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_port_actual_named_aggregate is
  port (n : in std_logic_vector(3 downto 0); c1, c2, c3 : out boolean);
end entity;
architecture rtl of vhdl_port_actual_named_aggregate is
  component vhdl_port_actual_named_aggregate_sub is
    port (a : in std_logic_vector(3 downto 0); y : out std_logic_vector(3 downto 0));
  end component;
  signal w, w2, w3 : std_logic_vector(3 downto 0);
  signal wa : std_logic_vector(7 downto 4);
begin
  -- the issue
  u1 : vhdl_port_actual_named_aggregate_sub
    port map (a => (3 => n(0), 2 => n(0), others => '0'), y => w);
  c1 <= w = (n(0) & n(0) & "00");
  -- low choices, and a range choice
  u2 : vhdl_port_actual_named_aggregate_sub
    port map (a => (0 => n(1), 2 downto 1 => n(2), others => '1'), y => w2);
  c2 <= w2 = ('1' & n(2) & n(2) & n(1));
  -- a formal that does not start at 0
  u3 : entity work.vhdl_port_actual_named_aggregate_hi
    port map (a => (6 => n(3), others => '0'), y => wa);
  c3 <= wa = ('0' & n(3) & "00");
end architecture;
