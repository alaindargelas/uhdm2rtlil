-- A guarded block whose guard is a clock edge, `b : block (rising_edge(clk)
-- and not clk'stable)` with `q <= guarded d` inside (Ashenden's flip-flop,
-- GhdlVests ap_a_fg_a_01): q is a flop on clk, the same as the process
-- `if rising_edge(clk) then r <= d; end if;` (#2027).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_guarded_edge_block is
  port (clk, d, en : in std_ulogic;
        q, qe : out std_ulogic;
        check_1, check_2 : out boolean);
end entity;
architecture test of vhdl_guarded_edge_block is
  signal r, re : std_ulogic;
begin
  b : block (rising_edge(clk) and not clk'stable) is
  begin
    q <= guarded d;
  end block b;
  b2 : block (falling_edge(clk) and en = '1') is
  begin
    qe <= guarded not d;
  end block b2;
  process (clk) is
  begin
    if rising_edge(clk) then
      r <= d;
    end if;
    if falling_edge(clk) and en = '1' then
      re <= not d;
    end if;
  end process;
  check_1 <= q = r;
  check_2 <= qe = re;
end architecture;
