-- A SLICE of a record field as a target, `r.data(7 downto 4) <= ...`
-- (GhdlSynth issue3096 / issue2234, neorv32's `ctrl.addr_reg_nxt(...)`).
-- extract_assigned_signals named the target by the hier_path's text, and
-- a VHDL slice carries `(7 downto 4)` -- spaces in an RTLIL identifier, so
-- the read aborted.  The SystemVerilog `[...]` form was already stripped.
library ieee;
use ieee.std_logic_1164.all;
package vhdl_record_field_slice_lhs_pkg is
  type out_t is record
    data : std_logic_vector(7 downto 0);
    v    : std_logic;
  end record;
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_record_field_slice_lhs_pkg.all;
entity vhdl_record_field_slice_lhs is
  port (a, b : in  std_logic_vector(3 downto 0);
        sel  : in  std_logic;
        y    : out std_logic_vector(7 downto 0);
        v    : out std_logic);
end entity;

architecture rtl of vhdl_record_field_slice_lhs is
  signal r : out_t;
begin
  process (all)
  begin
    r.v <= sel;
    if sel = '1' then
      r.data(7 downto 4) <= a;
    else
      r.data(7 downto 4) <= b;
    end if;
    r.data(3 downto 0) <= a xor b;
  end process;
  y <= r.data;
  v <= r.v;
end architecture;
