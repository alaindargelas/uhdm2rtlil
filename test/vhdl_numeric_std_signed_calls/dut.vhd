-- numeric_std calls are as signed as the type they RETURN (#2146, #2152,
-- #2153, #2154).  is_expr_signed() read every function call as unsigned:
-- a compare of to_integer(signed) was unsigned, a product with
-- to_signed(-3, 3) multiplied +5, and abs of a resize(...) did nothing.
-- A narrowing resize of a signed EXPRESSION also sized the expression by
-- the assignment first and then dropped its sign bit.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_numeric_std_signed_calls is
  port (a, b : in  signed(3 downto 0);
        u    : in  unsigned(3 downto 0);
        gt   : out std_logic;                 -- to_integer(a) > to_integer(u)
        gtn  : out std_logic;                 -- to_integer(a) > -2
        k    : out signed(6 downto 0);        -- a * to_signed(-3, 3)
        r    : out signed(4 downto 0);        -- resize(a * b, 5)
        q    : out signed(2 downto 0);        -- resize(a + b, 3)
        m    : out signed(3 downto 0));       -- abs resize(b, 4)
end entity;

architecture rtl of vhdl_numeric_std_signed_calls is
begin
  gt  <= '1' when to_integer(a) > to_integer(u) else '0';
  gtn <= '1' when to_integer(a) > -2 else '0';
  k   <= a * to_signed(-3, 3);
  r   <= resize(a * b, 5);
  q   <= resize(a + b, 3);
  m   <= abs resize(b, 4);
end architecture;
