-- An array of UNCONSTRAINED vectors passed as a slice and re-indexed inside
-- the function by a local constant / variable / alias sized by 'length
-- (#2167, NvcRegress issue932): the read failed ("Could not find wire 'n'")
-- or the element read 0.
-- VHDL-2019: a variable of an array type whose element is unconstrained.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl19_func_unconstrained_elem_array is
  port (a0, a1, a2, a3 : in  std_logic_vector(7 downto 0);
        y0, y1, y2, y3 : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of vhdl19_func_unconstrained_elem_array is
  type t_arr is array (natural range <>) of std_logic_vector;
  function f_const (x : t_arr) return std_logic_vector is
    constant n : t_arr(0 to x'length - 1) := x;
  begin
    return n(0);
  end function;
  function f_var (x : t_arr) return std_logic_vector is
    variable n : t_arr(0 to x'length - 1) := x;
  begin
    return n(1);
  end function;
  function f_alias (x : t_arr) return std_logic_vector is
    alias n : t_arr(0 to x'length - 1) is x;
  begin
    return n(2);
  end function;
begin
  process (all)
    variable v : t_arr(0 to 3)(7 downto 0);
  begin
    v := (a0, a1, a2, a3);
    y0 <= f_const(v);              -- v(0)
    y1 <= f_const(v(1 to 3));      -- v(1)
    y2 <= f_var(v(1 to 3));        -- v(2)
    y3 <= f_alias(v(1 to 3));      -- v(3)
  end process;
end architecture;
