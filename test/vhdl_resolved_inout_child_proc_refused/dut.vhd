-- A child's inout port that a process drives ('1' or 'Z') is a second driver
-- of the parent's resolved signal: refused (#2211).
library ieee;
use ieee.std_logic_1164.all;
entity pull is
  port (s : inout std_logic; en : in std_logic);
end entity;
architecture a of pull is
begin
  process (en)
  begin
    if en = '1' then
      s <= '1';
    else
      s <= 'Z';
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_resolved_inout_child_proc_refused is
  port (d, en : in std_logic; q : out std_logic);
end entity;
architecture a of vhdl_resolved_inout_child_proc_refused is
  signal s : std_logic;
begin
  s <= d;
  u : entity work.pull port map (s => s, en => en);
  q <= s;
end architecture;
