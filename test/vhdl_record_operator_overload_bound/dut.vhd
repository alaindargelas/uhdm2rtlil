-- A user-defined operator on a record (GhdlSynth issue2177
-- clock_functions_pack's `"=" (clk1 : r_clk; op2 : std_logic)`): since
-- Surelog #4704 / #4710 `c = '1'` is a func_call bound to the package's
-- "=", so it reads as `c.v = '1'`, not as a compare of the record's packed
-- bits (which read_uhdm refused while Surelog emitted the predefined `=`).
library ieee;
use ieee.std_logic_1164.all;
package vhdl_record_operator_overload_bound_pkg is
  type r is record a : std_logic; v : std_logic; end record;
  function "=" (x : r; y : std_logic) return boolean;
end;
package body vhdl_record_operator_overload_bound_pkg is
  function "=" (x : r; y : std_logic) return boolean is begin return x.v = y; end;
end;
library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_record_operator_overload_bound_pkg.all;
entity vhdl_record_operator_overload_bound is
  port (a, v : in std_logic; o : out boolean);
end;
architecture rtl of vhdl_record_operator_overload_bound is
  signal c : r;
begin
  c <= (a => a, v => v);
  o <= c = '1';
end;
