-- #2376: a select of the result of a function returning an UNCONSTRAINED
-- vector type indexes the RETURNED value's range, which the type does not
-- give.  std_logic_1164's logical operators return (1 to n), so
-- inv(x)(1) is the LEFTMOST bit of `not x`; it was read as (3 downto 0),
-- bit 1.  numeric_std's operators return (n - 1 downto 0), which stays.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_unconstrained_result_select is
  port (x, y : in std_logic_vector(3 downto 0);
        j    : in integer range 0 to 3;
        o1, o4, oj, a2, u3 : out std_logic;
        s23  : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of vhdl_func_unconstrained_result_select is
  function inv (v : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return not v;
  end function;
  function both (a, b : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return a and b;
  end function;
  function uinv (v : std_logic_vector(3 downto 0)) return unsigned is
  begin
    return not unsigned(v);
  end function;
begin
  o1  <= inv(x)(1);
  o4  <= inv(x)(4);
  oj  <= inv(x)(j + 1);
  s23 <= inv(x)(2 to 3);
  a2  <= both(x, y)(2);
  u3  <= uinv(y)(3);
end architecture;
