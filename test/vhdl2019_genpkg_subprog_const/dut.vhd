-- A generic subprogram whose generic is an interface package
-- (`generic (package p is new work.gp generic map (<>))`), called with
-- CONSTANT actuals: the compile-time evaluator must read the instantiated
-- package's generic N and constant TWICE (gp3: 3 and 6), not 0 (#2395).
-- y1..y3 add a folded call to the input; y4 is the run-time call.
package gp is
    generic ( N : natural );
    constant TWICE : natural := 2 * N;
    function scale (x : natural) return integer;
end package;
package body gp is
    function scale (x : natural) return integer is
    begin
        return x * N;
    end function;
end package body;
package gp3 is new work.gp generic map (N => 3);

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl2019_genpkg_subprog_const is
    port ( a : in std_logic_vector(7 downto 0);
           y1, y2, y3 : out std_logic_vector(7 downto 0);
           y4 : out std_logic_vector(9 downto 0) );
end entity;

architecture rtl of vhdl2019_genpkg_subprog_const is
    function apply
        generic ( package p is new work.gp generic map (<>) )
        parameter ( x, y : natural ) return integer is
    begin
        return p.scale(x) + y * p.TWICE;
    end function;
    function apply3 is new apply generic map (p => work.gp3);
    function sc generic ( package p is new work.gp generic map (<>) )
        parameter ( x : natural ) return integer is
    begin
        return p.scale(x);
    end function;
    function sc3 is new sc generic map (p => work.gp3);
    function tw generic ( package p is new work.gp generic map (<>) )
        parameter ( x : natural ) return integer is
    begin
        return x * p.TWICE;
    end function;
    function tw3 is new tw generic map (p => work.gp3);
begin
    y1 <= std_logic_vector(unsigned(a) + to_unsigned(apply3(11, 4), 8));  -- 33 + 24 = 57
    y2 <= std_logic_vector(unsigned(a) + to_unsigned(sc3(11), 8));        -- 33
    y3 <= std_logic_vector(unsigned(a) + to_unsigned(tw3(11), 8));        -- 66
    y4 <= std_logic_vector(to_unsigned(apply3(to_integer(unsigned(a)), 0), 10));  -- 3 * a
end architecture;
