-- A VHDL actual is self-determined (#2540): the call site's context width
-- is not the formal's.  bit0(eq2(s, resize("0011", 4) + "0001")) inlines
-- eq2 through import_func_call_comb, which imported the sum at bit0's ONE
-- bit (1'1 + 1'1), and the unconstrained formal b took that bit: y2 read
-- s = 0 instead of s = 4.  y0 / y1 (a non-constant sum, and the known()
-- guard) read right before the fix too.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package vfcasd_p is
  function known(a : unsigned) return boolean;
  function known(a, b : unsigned) return boolean;
  function to_u(x : boolean) return unsigned;
  function eq(a, b : unsigned) return unsigned;
  function eq2(a, b : unsigned) return unsigned;
  function bit0(x : unsigned) return std_logic;
end package;
package body vfcasd_p is
  function known(a : unsigned) return boolean is
  begin
    for i in a'range loop
      if not (a(i) = '0' or a(i) = '1') then return false; end if;
    end loop;
    return true;
  end function;
  function known(a, b : unsigned) return boolean is
  begin
    return known(a) and known(b);
  end function;
  function to_u(x : boolean) return unsigned is
  begin
    if x then return "1"; end if;
    return "0";
  end function;
  function eq(a, b : unsigned) return unsigned is
  begin
    if not known(a, b) then return "X"; end if;
    return to_u(a = b);
  end function;
  function eq2(a, b : unsigned) return unsigned is
  begin
    return to_u(a = b);
  end function;
  function bit0(x : unsigned) return std_logic is
  begin
    return x(x'right);
  end function;
end package body;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.vfcasd_p.all;
entity vhdl_func_comb_actual_self_determined is
  port (s : in std_logic_vector(3 downto 0); c : in std_logic_vector(1 downto 0);
        y0, y1, y2 : out std_logic);
end entity;
architecture a of vhdl_func_comb_actual_self_determined is
begin
  y0 <= bit0(eq(unsigned(s), resize(unsigned(c), 4) + unsigned'("0001")));
  y1 <= bit0(eq2(unsigned(s), resize(unsigned(c), 4) + unsigned'("0100")));
  y2 <= bit0(eq2(unsigned(s), resize(unsigned'("0011"), 4) + unsigned'("0001")));
end architecture;
