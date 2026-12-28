-- An alias of an unconstrained array formal (#2504): a slice of the alias
-- selects ELEMENTS, and the alias maps the formal by position, left to left,
-- so over a descending actual a(1) is the actual's LEFT element.
package vhdl_func_alias_formal_slice_pkg is
    type w_array is array (integer range <>) of bit_vector(3 downto 0);
    function cut(x : w_array; low, high : integer) return w_array;
    function pick(x : w_array; i : integer) return bit_vector;
end package;

package body vhdl_func_alias_formal_slice_pkg is
    function cut(x : w_array; low, high : integer) return w_array is
        alias a : w_array(1 to x'length) is x;
    begin
        return a(low to high);
    end function;

    function pick(x : w_array; i : integer) return bit_vector is
        alias a : w_array(1 to x'length) is x;
    begin
        return a(i);
    end function;
end package body;

use work.vhdl_func_alias_formal_slice_pkg.all;

entity vhdl_func_alias_formal_slice is
    port (a : in  bit_vector(19 downto 0);
          b : in  bit_vector(19 downto 0);
          y : out bit_vector(11 downto 0);
          w : out bit_vector(7 downto 0);
          z : out bit_vector(7 downto 0);
          u : out bit_vector(11 downto 0);
          e : out bit_vector(3 downto 0);
          q : out boolean);
end entity;

architecture rtl of vhdl_func_alias_formal_slice is
begin
    process (all) is
        variable x  : w_array(1 to 5);
        variable v  : w_array(4 downto 0);
        variable r3 : w_array(1 to 3);
        variable r2 : w_array(1 to 2);
    begin
        for i in 1 to 5 loop x(i) := a(4*i - 1 downto 4*i - 4); end loop;
        for i in 0 to 4 loop v(i) := b(4*i + 3 downto 4*i); end loop;
        r3 := cut(x, 1, 3); y <= r3(1) & r3(2) & r3(3);
        r2 := cut(x, 4, 5); w <= r2(1) & r2(2);
        r2 := cut(v, 1, 2); z <= r2(1) & r2(2);
        r3 := cut(v, 3, 5); u <= r3(1) & r3(2) & r3(3);
        e <= pick(v, 2) xor pick(x, 4);
        -- the call's value compared with an aggregate, element by element
        q <= cut(v, 1, 2) = (b(19 downto 16), a(3 downto 0));
    end process;
end architecture;
