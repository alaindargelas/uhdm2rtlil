-- The predefined maximum / minimum inside a function folded at compile
-- time (a call with constant actuals): the value is a constant (#2505).
-- Integer actuals are the predefined function, compared signed.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_const_eval_maximum is
  port (y1 : out std_logic_vector(7 downto 0);
        y2 : out std_logic_vector(5 downto 0);
        y3 : out std_logic_vector(9 downto 0);
        y4 : out integer range -16 to 16;
        a  : in  integer range -16 to 16;
        y5, y6, y7 : out integer range -16 to 16);
end entity;
architecture a of vhdl_func_const_eval_maximum is
  function g(x : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return std_logic_vector(resize(unsigned(x), maximum(8, 4)));
  end function;
  function h(x : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return std_logic_vector(resize(signed(x), minimum(6, 12)));
  end function;
  function k(x : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return std_logic_vector(resize(signed(x), maximum(maximum(3, 10), 7)));
  end function;
  function m(p, q : integer) return integer is
  begin
    return minimum(p, q) + maximum(-3, -9);
  end function;
begin
  y1 <= g("0101");
  y2 <= h("1010");
  y3 <= k("1001");
  y4 <= m(-5, 2);
  -- Not folded: the predefined one, compared signed.  (Surelog bound
  -- numeric_std's MINIMUM (UNSIGNED, NATURAL) to minimum(-3, 5) before
  -- chipsalliance/Surelog#4951 was fixed.)
  y5 <= minimum(-3, 5);
  y6 <= minimum(a, 5);
  y7 <= maximum(-3, a);
end architecture;
