-- An element of a package function's formal selected by an attribute of
-- that formal (#2501).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package vhdl_pkg_func_formal_attr_elem_pkg is
  function fl(x, n : unsigned) return unsigned;
  function fh(x, n : unsigned) return unsigned;
  function fm(x, n : unsigned) return unsigned;
  function fi(x, n : unsigned) return unsigned;
end package;
package body vhdl_pkg_func_formal_attr_elem_pkg is
  function fl(x, n : unsigned) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    if n < x'length then
      r := unsigned(shift_right(signed(x), to_integer(n)));
    else
      r := (others => x(x'left));
    end if;
    return r;
  end function;
  function fh(x, n : unsigned) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    if n < x'length then
      r := unsigned(shift_right(signed(x), to_integer(n)));
    else
      r := (others => x(x'high));
    end if;
    return r;
  end function;
  function fm(x, n : unsigned) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    if n < x'length then
      r := unsigned(shift_right(signed(x), to_integer(n)));
    else
      r := (others => x(x'length - 1));
    end if;
    return r;
  end function;
  function fi(x, n : unsigned) return unsigned is
    variable r : unsigned(x'length - 1 downto 0) := (others => x(x'left));
  begin
    if n < x'length then
      r := unsigned(shift_right(signed(x), to_integer(n)));
    end if;
    return r;
  end function;
end package body;
