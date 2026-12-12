-- A selection of a VALUE, not of an object (Surelog #4492): the select
-- indexes the call's result, in the result's own index range.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_value_selection is
  port (n  : in  natural range 0 to 255;
        a  : in  std_logic_vector(7 downto 0);
        b  : in  bit_vector(0 to 7);
        y1 : out std_logic_vector(3 downto 0);
        y2 : out std_logic_vector(3 downto 0);
        y3 : out std_logic;
        y4 : out bit_vector(0 to 2);
        y5 : out bit_vector(0 to 1));
end entity;

architecture rtl of vhdl_value_selection is
  subtype byte is std_logic_vector(7 downto 0);
  subtype ubyte is bit_vector(0 to 7);
  function swap(x : byte) return byte is
  begin
    return x(3 downto 0) & x(7 downto 4);
  end function;
  function rev(x : ubyte) return ubyte is
    variable r : ubyte;
  begin
    for i in 0 to 7 loop
      r(i) := x(7 - i);
    end loop;
    return r;
  end function;
begin
  y1 <= std_logic_vector(to_unsigned(n, 8)(7 downto 4) xor to_unsigned(n, 8)(3 downto 0));  -- numeric_std result
  y2 <= swap(a)(3 downto 0) xor swap(a)(7 downto 4);                              -- constrained, descending
  y3 <= swap(a)(5);                                       -- one element
  y4 <= rev(b)(2 to 4) xor rev(b)(5 to 7);
  y5 <= rev(b)(0 to 1);                                   -- constrained, ascending
end architecture;
