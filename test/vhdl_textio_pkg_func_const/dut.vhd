-- A package constant whose value is a function call, and a clocked process
-- that also writes a TEXTIO line.  The newer Surelog binds `write` /
-- `writeline` to their library bodies and leaves the constant's call
-- unfolded; the reader inlined std_logic_1164's `write` ("Could not find
-- wire 'mvl9_to_char'") and built the constant's call in no module (SIGSEGV).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package cfg_fn_pkg is
  type cfg_t is record
    step  : std_logic_vector(3 downto 0);
    flip  : std_logic_vector(3 downto 0);
  end record;
  function make_cfg(f : std_logic_vector(3 downto 0)) return cfg_t;
end package;

package body cfg_fn_pkg is
  function make_cfg(f : std_logic_vector(3 downto 0)) return cfg_t is
    variable c : cfg_t;
  begin
    c.step := not f;
    c.flip := f;
    return c;
  end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use work.cfg_fn_pkg.all;

package cfg_pkg is
  constant CFG : cfg_t := make_cfg("1010");
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.cfg_fn_pkg.all;
use work.cfg_pkg.all;

entity vhdl_textio_pkg_func_const is
  port (clk : in  std_logic;
        d   : in  std_logic_vector(3 downto 0);
        q   : out std_logic_vector(3 downto 0);
        s   : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_textio_pkg_func_const is
begin
  process (clk)
    variable l : line;
  begin
    if rising_edge(clk) then
      q <= d xor CFG.flip;
      write(l, d);
      writeline(output, l);
    end if;
  end process;
  s <= std_logic_vector(unsigned(d) + unsigned(CFG.step));
end architecture;
