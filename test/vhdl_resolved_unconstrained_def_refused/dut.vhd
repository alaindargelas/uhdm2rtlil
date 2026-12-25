-- An entity with an UNCONSTRAINED array port, whose one instance has the
-- width the definition measures: the instance shares the module read_uhdm
-- built from the definition, where po'left has no value yet.  po(po'left)
-- and po(po'left to po'right) are the same element, driven twice: std_logic
-- resolution makes y 'X' for a /= b (nvc 1.23.1: a = '0', b = '1' gives
-- y = 'X'); main read y = a, and tied the input b to a.
library ieee; use ieee.std_logic_1164.all;
package vhdl_resolved_unconstrained_def_p is
  type sl_arr is array (natural range <>) of std_logic;
end;
library ieee; use ieee.std_logic_1164.all;
use work.vhdl_resolved_unconstrained_def_p.all;
entity vhdl_resolved_unconstrained_def_sub is
  port (a, b : in std_logic; po : out sl_arr);
end;
architecture rtl of vhdl_resolved_unconstrained_def_sub is
begin
  po(po'left) <= a;
  po(po'left to po'right) <= (others => b);
end;
library ieee; use ieee.std_logic_1164.all;
use work.vhdl_resolved_unconstrained_def_p.all;
entity vhdl_resolved_unconstrained_def_refused is
  port (a, b : in std_logic; y : out std_logic);
end;
architecture rtl of vhdl_resolved_unconstrained_def_refused is
  signal so : sl_arr(0 to 0);
begin
  u: entity work.vhdl_resolved_unconstrained_def_sub port map (a => a, b => b, po => so);
  y <= so(0);
end;
