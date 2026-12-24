-- A child's inout port that drives '1' in one branch and 'Z' in the other
-- is a second driver of the parent's resolved signal: std_logic resolution
-- is not modelled, refused (#2211).
-- A child that drives only 'Z' onto its inout adds nothing
-- (vhdl_z_driver_resolved).
library ieee;
use ieee.std_logic_1164.all;
entity pull is
  port (s : inout std_logic; en : in std_logic);
end entity;
architecture a of pull is
begin
  s <= '1' when en = '1' else 'Z';
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_resolved_inout_child_refused is
  port (d, en : in std_logic; q : out std_logic);
end entity;
architecture a of vhdl_resolved_inout_child_refused is
  signal s : std_logic;
begin
  s <= d;
  u : entity work.pull port map (s => s, en => en);
  q <= s;
end architecture;
