-- A PACKAGE constant whose initialiser the compile-time evaluator cannot
-- complete (`?=`, #2305), read by the design only through a package
-- function (`lookup(i)` returns `t(i)`).  The package is read before the
-- modules, so the check runs at the end of the read.  Refused.
-- nvc 1.23.1: tab(2) = (0, 1, 0, 1), so o = lookup(i).
package xfold_pc_pkg is
  type iv is array (0 to 3) of integer;
  function tab (n : integer) return iv;
end package;
package body xfold_pc_pkg is
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
end package body;

use work.xfold_pc_pkg.all;
package xfold_pc_tab is
  constant t : iv := tab(2);
  function lookup (k : integer) return integer;
end package;
package body xfold_pc_tab is
  function lookup (k : integer) return integer is
  begin
    return t(k);
  end function;
end package body;

use work.xfold_pc_tab.all;
entity vhdl_xfold_package_constant_refused is
  port ( i : in integer range 0 to 3; o : out integer );
end entity;
architecture a of vhdl_xfold_package_constant_refused is
begin
  o <= lookup(i);
end architecture;
