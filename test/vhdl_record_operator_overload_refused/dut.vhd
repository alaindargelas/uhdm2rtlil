-- A user-defined operator on a record (GhdlSynth issue2177
-- clock_functions_pack's `"=" (clk1 : r_clk; op2 : std_logic)`): Surelog
-- emits `c = '1'` as the predefined `=`, with no binding to the function
-- (Surelog #4704).  Read as the predefined operator it compared the
-- record's packed bits; it must be refused.
library ieee;
use ieee.std_logic_1164.all;
package vhdl_record_operator_overload_refused_pkg is
  type r is record a : std_logic; v : std_logic; end record;
  function "=" (x : r; y : std_logic) return boolean;
end;
package body vhdl_record_operator_overload_refused_pkg is
  function "=" (x : r; y : std_logic) return boolean is begin return x.v = y; end;
end;
library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_record_operator_overload_refused_pkg.all;
entity vhdl_record_operator_overload_refused is
  port (a, v : in std_logic; o : out boolean);
end;
architecture rtl of vhdl_record_operator_overload_refused is
  signal c : r;
begin
  c <= (a => a, v => v);
  o <= c = '1';
end;
