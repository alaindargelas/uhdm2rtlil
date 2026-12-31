-- A signal / variable initial value given as a NAMED aggregate
-- ((19 => '1', others => '0')) keys the object's own index range (#2560):
-- read_uhdm put the '1' at bit 1 whatever the index, on an ascending and a
-- descending vector alike (GhdlGna issue50 fsm_15 / fsm_23, a one-hot state
-- register that started in the wrong state).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_signal_init_named_aggregate is
  port (clk, d : in std_logic;
        y, y20, z, z18, vo : out std_logic);
end entity;
architecture rtl of vhdl_signal_init_named_aggregate is
  signal q : std_logic_vector(0 to 21) := (19 => '1', others => '0');
  signal k : std_logic_vector(21 downto 0) := (19 => '1', others => '0');
begin
  process (clk) begin
    if rising_edge(clk) then
      q <= q(1 to 21) & d;
      k <= k(20 downto 0) & d;
    end if;
  end process;
  process (clk)
    variable v : std_logic_vector(0 to 7) := (5 => '1', others => '0');
  begin
    if rising_edge(clk) then
      v := v(1 to 7) & d;
      vo <= v(4);
    end if;
  end process;
  y <= q(19);
  y20 <= q(20);
  z <= k(19);
  z18 <= k(18);
end architecture;
