-- A PACKAGE constant `t` whose initialiser the compile-time evaluator cannot
-- complete (`?=`, #2305), read only in the body of a package function
-- `lookup` that the design never calls.  The X reaches nothing the design
-- computes: the read succeeds and o = i is proven (#2305 refuses only a
-- read of the value).
-- nvc 1.23.1: o = i.
package xfold_pu_pkg is
  type iv is array (0 to 3) of integer;
  function tab (n : integer) return iv;
end package;
package body xfold_pu_pkg is
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
end package body;

use work.xfold_pu_pkg.all;
package xfold_pu_tab is
  constant t : iv := tab(2);
  function lookup (k : integer) return integer;
end package;
package body xfold_pu_tab is
  function lookup (k : integer) return integer is
  begin
    return t(k);
  end function;
end package body;

use work.xfold_pu_tab.all;
entity vhdl_xfold_package_uncalled is
  port ( i : in integer range 0 to 3; o : out integer range 0 to 3 );
end entity;
architecture a of vhdl_xfold_package_uncalled is
begin
  o <= i;
end architecture;
