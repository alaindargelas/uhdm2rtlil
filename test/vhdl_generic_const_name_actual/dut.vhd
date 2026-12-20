-- An entity generic of an array type whose ACTUAL is a constant's NAME
-- (`generic map (C => TAB)`, #2337): `C(sel)` read TAB(3 - sel).  The
-- whole-constant read converted TAB to the signal layout, and the
-- generic, itself a constant, is read in the folded one.  The same
-- entity with the aggregate written as the actual was right.
package vhdl_generic_const_name_actual_pkg is
  type tab_t is array (natural range <>) of bit_vector(3 downto 0);
end package;

use work.vhdl_generic_const_name_actual_pkg.all;
entity vhdl_generic_const_name_actual_sub is
  generic ( C : tab_t );
  port ( sel : in natural range 0 to 3; e : out bit_vector(3 downto 0) );
end entity;
architecture a of vhdl_generic_const_name_actual_sub is
begin
  e <= C(sel);
end architecture;

use work.vhdl_generic_const_name_actual_pkg.all;
entity vhdl_generic_const_name_actual is
  port ( s : in natural range 0 to 3;
         y_name, y_aggr : out bit_vector(3 downto 0) );
end entity;
architecture test of vhdl_generic_const_name_actual is
  constant TAB : tab_t := (x"3", x"5", x"a", x"c");
begin
  u1: entity work.vhdl_generic_const_name_actual_sub generic map (C => TAB)
      port map (sel => s, e => y_name);
  u2: entity work.vhdl_generic_const_name_actual_sub generic map (C => (x"3", x"5", x"a", x"c"))
      port map (sel => s, e => y_aggr);
end architecture;
