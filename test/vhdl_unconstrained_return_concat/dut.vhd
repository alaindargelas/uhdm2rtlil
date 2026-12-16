-- A function with an UNCONSTRAINED return type that returns something
-- WIDER than its argument (#2133): `return x & c`.  The return-width
-- rules measured an unconstrained formal as nothing, so the concatenation
-- had no width and the result fell back to the argument's: the top bit was
-- dropped.  A formal now measures as its actual, a literal as its size.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_unconstrained_return_concat is
  port (v : in  std_logic_vector(3 downto 0);
        w : in  std_logic_vector(1 downto 0);
        y : out std_logic_vector(4 downto 0);     -- app(v, w(0) xor w(1))
        z : out std_logic_vector(5 downto 0));    -- cat(v, w)
end entity;

architecture rtl of vhdl_unconstrained_return_concat is
  function app(x : std_logic_vector; c : std_logic) return std_logic_vector is
  begin
    return x & c;
  end function;
  function cat(a, b : std_logic_vector) return std_logic_vector is
  begin
    return b & a;
  end function;
begin
  y <= app(v, w(0) xor w(1));
  z <= cat(v, w);
end architecture;
