-- An `if` whose every arm does nothing, with an edge test in it, is no
-- clock: `if en = '1' then if rising_edge(clk) ... elsif falling_edge(c2)
-- then null;` is a flop on clk enabled by en, and a process whose only edge
-- test sits in such an `if` writes nothing (#2027, GhdlGna issue2598).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_edge_noop_arm is
  port (clk, c2, en, d : in std_logic;
        v : in std_logic_vector(3 downto 0);
        q : out std_logic;
        r : out std_logic_vector(3 downto 0));
end entity;
architecture a of vhdl_edge_noop_arm is
begin
  p1 : process (clk, c2, en)
  begin
    if en = '1' then
      if rising_edge(clk) then
        q <= d;
      end if;
    elsif falling_edge(c2) then
      null;
    end if;
  end process;

  p2 : process (clk)
  begin
    if rising_edge(clk) then
      if v = "0000" then
        null;
      end if;
      r <= v;
    end if;
  end process;

  p3 : process (c2)
  begin
    if rising_edge(c2) then
      null;
    end if;
  end process;
end architecture;
