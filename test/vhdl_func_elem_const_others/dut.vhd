-- A function-local `constant c : x'element := (others => '1')` (#2405):
-- its width is the element width of THIS call's actual, an unconstrained
-- array of std_logic_vector.  The compile-time evaluator gave up on the
-- aggregate and the call read X.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_func_elem_const_others is
    port ( a : in  std_logic_vector(5 downto 0);
           b : in  std_logic_vector(2 downto 0);
           y : out std_logic_vector(5 downto 0);
           z : out std_logic_vector(2 downto 0);
           p : out std_logic );
end entity;

architecture rtl of vhdl_func_elem_const_others is
    type arr is array (natural range <>) of std_logic_vector;
    -- first element inverted by an all-ones constant of the element's width
    function inv (x : arr) return std_logic_vector is
        constant c : x'element := (others => '1');
    begin
        return x(x'left) xor c;
    end;
    -- folded at compile time: the direction of the element subtype
    function up (x : arr) return boolean is
        constant c : x'element := (others => '1');
    begin
        return c'ascending;
    end;
    constant k : arr(0 to 1)(5 downto 0) := ("000000", "111111");
    constant u : arr(1 to 2)(2 to 4) := ("000", "111");
    signal sa : arr(0 to 1)(5 downto 0);
    signal sb : arr(1 to 2)(2 to 4);
begin
    sa <= (a, not a);
    sb <= (b, "000");
    y <= inv(sa);
    z <= inv(sb);
    -- not up(k) and up(u) are both TRUE: p = a(0) xor b(0)
    p <= (a(0) xor b(0)) when (not up(k)) and up(u) else '0';
end architecture;
