-- A clocked process written with a leading `wait until <edge>` (#2020).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_wait_until_edge is
  port (clk, en, d : in  std_logic;
        cs : in std_logic_vector(0 to 1);
        q1, q2, q3, q4, q5 : out std_logic);
end entity;

architecture rtl of vhdl_wait_until_edge is
  
begin
  -- the edge alone
  p1 : process
  begin
    wait until rising_edge(clk);
    q1 <= d;
  end process;

  -- falling edge, with a process variable
  p2 : process
    variable v : std_logic;
  begin
    wait until falling_edge(clk);
    v := not d;
    q2 <= v;
  end process;

  -- the edge ANDed with an enable
  p3 : process
  begin
    wait until rising_edge(clk) and en = '1';
    q3 <= d;
  end process;

  -- an element of a vector as the clock: inside the edge call Surelog hands
  -- `cs(1)` over as an unbound call, which imported as no clock at all
  p4 : process
  begin
    wait until rising_edge(cs(1));
    q4 <= d;
  end process;

  -- the same in the sensitivity-list form
  p5 : process(cs)
  begin
    if falling_edge(cs(0)) then
      q5 <= d;
    end if;
  end process;
end architecture;

