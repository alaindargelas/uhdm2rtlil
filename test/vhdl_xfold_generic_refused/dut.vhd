-- A GENERIC whose default is a call the compile-time evaluator cannot
-- complete (`?=`, #2305), as NvcRegress issue843's `w := weight(DIM)`.
-- The value enters the child's $paramod as a constant, so no wire stands
-- for it: the read is refused because the child reads the generic.
-- nvc 1.23.1: tab(2) = (0, 1, 0, 1), so o = i + 1.
package xfold_gen_pkg is
  type iv is array (0 to 3) of integer;
  function tab (n : integer) return iv;
end package;
package body xfold_gen_pkg is
  function tab (n : integer) return iv is
    variable r : iv;
  begin
    for k in 0 to 3 loop
      r(k) := bit'pos('1' ?= bit'val((k - n) mod 2));
    end loop;
    return r;
  end function;
end package body;

use work.xfold_gen_pkg.all;
entity xfold_gen_child is
  generic ( k : natural := 0; t : iv := tab(2) );
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of xfold_gen_child is
begin
  o <= t(k) + i;
end architecture;

entity vhdl_xfold_generic_refused is
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of vhdl_xfold_generic_refused is
begin
  u : entity work.xfold_gen_child generic map (k => 1) port map (i => i, o => o);
end architecture;
