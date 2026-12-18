-- The twin of vhdl_edge_user_fn_record_clock: the same clock-wrapping
-- function, but its result is a VALUE driven onto a port (GhdlSynth
-- issue2177's clock_functions_pack.use), not the edge test of a clocked
-- process.  No flop computes "this is a rising edge" as data, so the read
-- must stop at the IEEE edge in the function's body (#2027).
library ieee;
use ieee.std_logic_1164.all;
package vhdl_edge_user_fn_value_refused_pkg is
  type r_clk is record
    base : std_logic;
    rise : std_logic;
  end record;
  function rising_edge(signal clk : r_clk) return boolean;
end;
package body vhdl_edge_user_fn_value_refused_pkg is
  function rising_edge(signal clk : r_clk) return boolean is
  begin
    return rising_edge(clk.base) and clk.rise = '1';
  end;
end;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_edge_user_fn_value_refused_pkg.all;
entity vhdl_edge_user_fn_value_refused is
  port (clk  : in  std_logic;
        rise : in  std_logic;
        o    : out boolean);
end;
architecture rtl of vhdl_edge_user_fn_value_refused is
  signal c : r_clk;
begin
  c <= (base => clk, rise => rise);
  o <= rising_edge(c);
end;
