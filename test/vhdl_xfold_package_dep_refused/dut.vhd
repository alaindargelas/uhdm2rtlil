-- A PACKAGE constant `t` whose initialiser the compile-time evaluator cannot
-- complete (`?=`, #2305), and a second package constant `u` that only names
-- it (`u : iv2 := (others => t)`).  The design reads `u`, never `t`: `u`
-- rests on the same X and the read is refused.
-- nvc 1.23.1: t = (0, 1, 0, 1), so o = u(0)(i) = t(i).
package xfold_pd_pkg is
  type iv is array (0 to 3) of integer;
  type iv2 is array (0 to 1) of iv;
  function tab (n : integer) return iv;
end package;
package body xfold_pd_pkg is
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
end package body;

use work.xfold_pd_pkg.all;
package xfold_pd_tab is
  constant t : iv := tab(2);
  constant u : iv2 := (others => t);
end package;

use work.xfold_pd_pkg.all;
use work.xfold_pd_tab.all;
entity vhdl_xfold_package_dep_refused is
  port ( i : in integer range 0 to 3; o : out integer );
end entity;
architecture a of vhdl_xfold_package_dep_refused is
begin
  o <= u(0)(i);
end architecture;
