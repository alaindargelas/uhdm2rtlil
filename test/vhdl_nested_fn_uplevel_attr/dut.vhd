-- A function nested in another reads the enclosing function's formals
-- up-level, attributes included (`return s'length`), and an empty string
-- actual has 'length 0 (NvcUnit simp/issue345).  Folded at compile time.
package vhdl_nested_fn_uplevel_attr_pkg is
  function len_of (s : string) return natural;
  function len_plus (s : string; x : natural) return natural;
end package;

package body vhdl_nested_fn_uplevel_attr_pkg is
  function len_of (s : string) return natural is
    function inner return natural is
    begin
      return s'length;
    end;
  begin
    return inner;
  end;

  function len_plus (s : string; x : natural) return natural is
    function inner (n : natural) return natural is
    begin
      return x + s'length + n;
    end;
  begin
    return inner(1);
  end;
end package body;

use work.vhdl_nested_fn_uplevel_attr_pkg.all;

entity vhdl_nested_fn_uplevel_attr is
  port (sel : in natural range 0 to 3;
        y   : out natural range 0 to 7);
end entity;

architecture rtl of vhdl_nested_fn_uplevel_attr is
begin
  with sel select y <=
    len_of("abc")      when 0,
    len_of("")         when 1,
    len_of("abcde")    when 2,
    len_plus("ab", 3)  when others;
end architecture;
